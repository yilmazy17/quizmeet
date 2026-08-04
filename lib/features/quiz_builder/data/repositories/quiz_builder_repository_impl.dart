import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;

import '../../../../core/error/error_reporter.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/cloud_functions_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/quiz_draft.dart';
import '../../domain/entities/seed_question_suggestion.dart';
import '../../domain/repositories/quiz_builder_repository.dart';
import '../category_cache_service.dart';

class QuizBuilderRepositoryImpl implements QuizBuilderRepository {
  QuizBuilderRepositoryImpl({
    required AuthService authService,
    required CategoryCacheService categoryCache,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _authService = authService,
       _categoryCache = categoryCache,
       _firestore = firestore ?? FirestorePaths.instance,
       _functions = functions ?? CloudFunctionsService.instance;

  final AuthService _authService;
  final CategoryCacheService _categoryCache;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  @override
  Future<Result<List<Category>>> fetchCategories() async {
    try {
      return Ok(await _categoryCache.categories());
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-categories',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-categories-failed'));
    }
  }

  @override
  Future<Result<List<Subcategory>>> fetchSubcategories(
    String categoryId,
  ) async {
    try {
      return Ok(await _categoryCache.subcategories(categoryId));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-subcategories',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-subcategories-failed'),
      );
    }
  }

  @override
  Future<Result<List<SeedQuestionSuggestion>>> fetchSeedSuggestions({
    required String categoryId,
    String? subcategoryId,
    required QuizLanguage language,
  }) async {
    try {
      var effectiveSubcategoryId = subcategoryId;
      if (effectiveSubcategoryId == null) {
        // No subcategory picked — fall back to a random one under this
        // category so a seed suggestion still shows up; which subcategory
        // it comes from doesn't matter for a starting-point suggestion.
        final subcategories = await _categoryCache.subcategories(categoryId);
        if (subcategories.isEmpty) return const Ok([]);
        effectiveSubcategoryId = (List.of(subcategories)..shuffle()).first.id;
      }
      final docs = await _categoryCache.seedQuestionDocs(
        categoryId: categoryId,
        subcategoryId: effectiveSubcategoryId,
      );
      final isTr = language == QuizLanguage.turkish;
      final suggestions = docs.map((data) {
        final options =
            (isTr ? data['options_tr'] : data['options_en'])
                as List<dynamic>? ??
            const [];
        return SeedQuestionSuggestion(
          questionText:
              (isTr ? data['question_tr'] : data['question_en']) as String? ??
              '',
          options: options.map((o) => o.toString()).toList(),
        );
      }).toList();
      return Ok(suggestions);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-seed-suggestions',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-seed-suggestions-failed'),
      );
    }
  }

  @override
  Future<Result<String>> publishQuiz(QuizDraft draft) async {
    try {
      final uid = _authService.currentUser!.uid;
      final editingQuizId = draft.editingQuizId;
      final quizRef = editingQuizId != null
          ? _firestore.collection(FirestorePaths.quizzes).doc(editingQuizId)
          : _firestore.collection(FirestorePaths.quizzes).doc();
      final batch = _firestore.batch();

      final bool isActiveAfterWrite;
      if (editingQuizId == null) {
        final existingCountSnapshot = await _firestore
            .collection(FirestorePaths.quizzes)
            .where('ownerId', isEqualTo: uid)
            .count()
            .get();
        final existingCount = existingCountSnapshot.count ?? 0;
        if (existingCount >= kMaxQuizzesPerOwner) {
          return const Err(BusinessRuleFailure('quiz-limit-reached'));
        }
        // Only the very first quiz a user ever creates becomes active
        // automatically (that's what clears the mandatory quiz-setup gate)
        // — any quiz added afterwards from My Quizzes starts inactive; the
        // user activates it explicitly via `activateQuiz` when ready.
        isActiveAfterWrite = existingCount == 0;
      } else {
        // Editing never changes a quiz's active status on its own (use My
        // Quizzes' "activate"/"delete" actions for that) — just read the
        // current value so the user-doc denormalization below stays correct
        // if this happens to be the active quiz.
        final currentSnapshot = await quizRef.get();
        isActiveAfterWrite = currentSnapshot.data()?['isActive'] == true;

        // Editing in place: drop the old question/answer docs so they can
        // be fully replaced below — simpler and safer than trying to diff
        // added/edited/removed questions doc-by-doc.
        final existingQuestions = await quizRef.collection('questions').get();
        for (final doc in existingQuestions.docs) {
          batch.delete(doc.reference);
          batch.delete(quizRef.collection('answers').doc(doc.id));
        }
      }

      final quizData = <String, dynamic>{
        'ownerId': uid,
        'language': draft.language.code,
        'categories': draft.categorySelections
            .map(
              (c) => {
                'categoryId': c.categoryId,
                'subcategoryId': c.subcategoryId,
              },
            )
            .toList(),
        'threshold': draft.threshold,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (editingQuizId == null) {
        quizData['createdAt'] = FieldValue.serverTimestamp();
        quizData['isActive'] = isActiveAfterWrite;
        batch.set(quizRef, quizData);
      } else {
        // `isActive` intentionally omitted — merge leaves it untouched.
        batch.set(quizRef, quizData, SetOptions(merge: true));
      }

      for (final question in draft.questions) {
        // The correct answer lives in a sibling `answers` subcollection
        // (same doc id) rather than on the question doc itself, so
        // security rules can let any authenticated user read `questions`
        // (needed to render a quiz for solving) while restricting `answers`
        // to the quiz owner and the `submitQuizAttempt` Cloud Function —
        // the correct answer must never reach a solving client (spec §3).
        // `ownerId` is denormalized onto these too (not just the parent
        // quiz doc) so security rules can check it directly instead of
        // `get()`-ing the parent — the quiz doc is created in this same
        // batch, and `get()` inside a rule sees pre-batch-commit state, so
        // it would see the parent as not-yet-existing and reject the write.
        final questionRef = quizRef.collection('questions').doc();
        batch.set(questionRef, {
          'ownerId': uid,
          'categoryId': question.categoryId,
          'subcategoryId': question.subcategoryId,
          'questionText': question.questionText,
          'options': question.options,
          'createdAt': FieldValue.serverTimestamp(),
        });
        batch.set(quizRef.collection('answers').doc(questionRef.id), {
          'ownerId': uid,
          'correctOptionIndex': question.correctOptionIndex,
        });
      }

      if (isActiveAfterWrite) {
        // Denormalized onto the user doc so browse can rank candidates by
        // shared top-level categories without an extra per-candidate quiz
        // read (spec §11 defers real precomputation to a Cloud Function).
        // Only written when this quiz is/remains the active one — a newly
        // created extra quiz or an edit to an inactive quiz shouldn't touch
        // which quiz Browse/Quiz Solve treat as this user's active one.
        batch.set(FirestorePaths.userDoc(_firestore, uid), {
          'activeQuizId': quizRef.id,
          'activeQuizCategoryIds': draft.categorySelections
              .map((c) => c.categoryId)
              .toList(),
          'activeQuizLanguage': draft.language.code,
        }, SetOptions(merge: true));
      }

      await batch.commit();

      if (editingQuizId != null) {
        // Best-effort: lifts the cooldown for solvers who'd previously
        // failed against this quiz so they can retry the edited version.
        // Doesn't affect the "quiz updated" outcome above if it fails —
        // it's a courtesy follow-up, not part of the edit itself.
        try {
          await _functions
              .httpsCallable('resetQuizCooldowns')
              .call<Map<String, dynamic>>({'quizId': editingQuizId});
        } catch (e, st) {
          ErrorReporter.capture(e, st, context: 'reset-quiz-cooldowns-failed');
        }
      }

      return Ok(quizRef.id);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'publish-quiz',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'publish-quiz-failed'));
    }
  }

  @override
  Future<Result<QuizDraft>> loadQuizForEdit(String quizId) async {
    try {
      final uid = _authService.currentUser!.uid;
      final quizRef = _firestore.collection(FirestorePaths.quizzes).doc(quizId);
      final quizSnapshot = await quizRef.get();
      final quizData = quizSnapshot.data();
      if (quizData == null) return const Err(NotFoundFailure('quiz-not-found'));

      final categorySelections =
          (quizData['categories'] as List<dynamic>? ?? const []).map((raw) {
            final entry = raw as Map<String, dynamic>;
            return QuizCategorySelection(
              categoryId: entry['categoryId'] as String,
              subcategoryId: entry['subcategoryId'] as String?,
            );
          }).toList();
      final threshold = (quizData['threshold'] as num?)?.toInt() ?? 1;

      final questionsSnapshot = await quizRef.collection('questions').get();
      // `answers` is owner-read-only (`resource.data.ownerId`) — Firestore
      // can't verify a list query is safe against a resource-data-dependent
      // rule unless the query itself is constrained by that same field, or
      // it denies the whole request outright (not just filters the result).
      final answersSnapshot = await quizRef
          .collection('answers')
          .where('ownerId', isEqualTo: uid)
          .get();
      final correctIndexByQuestionId = {
        for (final doc in answersSnapshot.docs)
          doc.id: (doc.data()['correctOptionIndex'] as num).toInt(),
      };

      final questions = questionsSnapshot.docs.map((doc) {
        final data = doc.data();
        return QuizQuestionDraft(
          localId: doc.id,
          categoryId: data['categoryId'] as String,
          subcategoryId: data['subcategoryId'] as String?,
          questionText: data['questionText'] as String,
          options: (data['options'] as List<dynamic>)
              .map((o) => o.toString())
              .toList(),
          correctOptionIndex: correctIndexByQuestionId[doc.id] ?? 0,
        );
      }).toList();

      return Ok(
        QuizDraft(
          language: QuizLanguage.fromCode(quizData['language']),
          categorySelections: categorySelections,
          questions: questions,
          threshold: threshold,
          editingQuizId: quizId,
        ),
      );
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'load-quiz-for-edit',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'load-quiz-for-edit-failed'),
      );
    }
  }

  @override
  Future<Result<bool>> hasActiveQuiz(String uid) async {
    try {
      final snapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      final activeQuizId = snapshot.data()?['activeQuizId'];
      return Ok(activeQuizId is String && activeQuizId.isNotEmpty);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'active-quiz-check',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'active-quiz-check-failed'),
      );
    }
  }
}
