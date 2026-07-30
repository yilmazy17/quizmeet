import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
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
  })  : _authService = authService,
        _categoryCache = categoryCache,
        _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final CategoryCacheService _categoryCache;
  final FirebaseFirestore _firestore;

  @override
  Future<Result<List<Category>>> fetchCategories() async {
    try {
      return Ok(await _categoryCache.categories());
    } on FirebaseException catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-categories', fallback: UnknownFailure(e.message ?? e.code)));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-categories-failed'));
    }
  }

  @override
  Future<Result<List<Subcategory>>> fetchSubcategories(String categoryId) async {
    try {
      return Ok(await _categoryCache.subcategories(categoryId));
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-subcategories', fallback: UnknownFailure(e.message ?? e.code)),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-subcategories-failed'));
    }
  }

  @override
  Future<Result<List<SeedQuestionSuggestion>>> fetchSeedSuggestions({
    required String categoryId,
    String? subcategoryId,
    required String languageCode,
  }) async {
    if (subcategoryId == null) return const Ok([]);
    try {
      final docs = await _categoryCache.seedQuestionDocs(categoryId: categoryId, subcategoryId: subcategoryId);
      final isTr = languageCode == 'tr';
      final suggestions = docs.map((data) {
        final options = (isTr ? data['options_tr'] : data['options_en']) as List<dynamic>? ?? const [];
        return SeedQuestionSuggestion(
          questionText: (isTr ? data['question_tr'] : data['question_en']) as String? ?? '',
          options: options.map((o) => o.toString()).toList(),
        );
      }).toList();
      return Ok(suggestions);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-seed-suggestions', fallback: UnknownFailure(e.message ?? e.code)),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-seed-suggestions-failed'));
    }
  }

  @override
  Future<Result<String>> publishQuiz(QuizDraft draft) async {
    try {
      final uid = _authService.currentUser!.uid;
      final quizRef = _firestore.collection(FirestorePaths.quizzes).doc();
      final batch = _firestore.batch();

      batch.set(quizRef, {
        'ownerId': uid,
        'isActive': true,
        'categories': draft.categorySelections
            .map((c) => {'categoryId': c.categoryId, 'subcategoryId': c.subcategoryId})
            .toList(),
        'threshold': draft.threshold,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      for (final question in draft.questions) {
        final questionRef = quizRef.collection('questions').doc();
        batch.set(questionRef, {
          'categoryId': question.categoryId,
          'subcategoryId': question.subcategoryId,
          'questionText': question.questionText,
          'options': question.options,
          'correctOptionIndex': question.correctOptionIndex,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // Denormalized onto the user doc so browse can rank candidates by
      // shared top-level categories without an extra per-candidate quiz
      // read (spec §11 defers real precomputation to a Cloud Function).
      batch.set(
        FirestorePaths.userDoc(_firestore, uid),
        {
          'activeQuizId': quizRef.id,
          'activeQuizCategoryIds': draft.categorySelections.map((c) => c.categoryId).toList(),
        },
        SetOptions(merge: true),
      );

      await batch.commit();
      return Ok(quizRef.id);
    } on FirebaseException catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'publish-quiz', fallback: UnknownFailure(e.message ?? e.code)));
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'publish-quiz-failed'));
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
        FriendlyError.from(e, st, context: 'active-quiz-check', fallback: UnknownFailure(e.message ?? e.code)),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'active-quiz-check-failed'));
    }
  }
}
