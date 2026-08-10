import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../../browse/data/browse_candidate_mapper.dart';
import '../../domain/entities/my_quiz_summary.dart';
import '../../domain/entities/quiz_attempt_candidate.dart';
import '../../domain/repositories/my_quizzes_repository.dart';
import '../my_quizzes_local_cache_service.dart';

class MyQuizzesRepositoryImpl implements MyQuizzesRepository {
  MyQuizzesRepositoryImpl({
    required AuthService authService,
    required MyQuizzesLocalCacheService localCache,
    FirebaseFirestore? firestore,
  }) : _authService = authService,
       _localCache = localCache,
       _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final MyQuizzesLocalCacheService _localCache;
  final FirebaseFirestore _firestore;

  @override
  List<MyQuizSummary>? readCachedQuizzes() => _localCache.read();

  @override
  Future<Result<List<MyQuizSummary>>> fetchMyQuizzes() async {
    try {
      final uid = _authService.currentUser!.uid;
      final snapshot = await _firestore
          .collection(FirestorePaths.quizzes)
          .where('ownerId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .get();

      final summaries = await Future.wait(
        snapshot.docs.map((doc) async {
          final data = doc.data();
          final categoryIds = (data['categories'] as List<dynamic>? ?? const [])
              .map((c) => (c as Map<String, dynamic>)['categoryId'] as String)
              .toList();
          // A single aggregate read regardless of how many questions exist,
          // rather than fetching every question doc just to count them.
          final countSnapshot = await doc.reference
              .collection('questions')
              .count()
              .get();

          return MyQuizSummary(
            quizId: doc.id,
            categoryIds: categoryIds,
            language: QuizLanguage.fromCode(data['language']),
            threshold: (data['threshold'] as num?)?.toInt() ?? 1,
            questionCount: countSnapshot.count ?? 0,
            isActive: data['isActive'] == true,
            createdAt:
                (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          );
        }),
      );

      // Fire-and-forget — next open (even after an app restart) reads this
      // instead of hitting Firestore again; see `readCachedQuizzes`.
      unawaited(_localCache.write(summaries));
      return Ok(summaries);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-my-quizzes',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'fetch-my-quizzes-failed'));
    }
  }

  @override
  Future<Result<void>> activateQuiz(String quizId) async {
    try {
      final uid = _authService.currentUser!.uid;
      final quizRef = _firestore.collection(FirestorePaths.quizzes).doc(quizId);
      final quizSnapshot = await quizRef.get();
      final quizData = quizSnapshot.data();
      if (quizData == null || quizData['ownerId'] != uid) {
        return const Err(NotFoundFailure('quiz-not-found'));
      }
      final categoryIds = (quizData['categories'] as List<dynamic>? ?? const [])
          .map((c) => (c as Map<String, dynamic>)['categoryId'] as String)
          .toList();
      final language = QuizLanguage.fromCode(quizData['language']);

      final batch = _firestore.batch();
      final priorActiveSnapshot = await _firestore
          .collection(FirestorePaths.quizzes)
          .where('ownerId', isEqualTo: uid)
          .where('isActive', isEqualTo: true)
          .get();
      for (final doc in priorActiveSnapshot.docs) {
        if (doc.id == quizId) continue;
        batch.update(doc.reference, {
          'isActive': false,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      batch.update(quizRef, {
        'isActive': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(FirestorePaths.userDoc(_firestore, uid), {
        'activeQuizId': quizId,
        'activeQuizCategoryIds': categoryIds,
        'activeQuizLanguage': language.code,
      }, SetOptions(merge: true));
      await batch.commit();
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'activate-quiz',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'activate-quiz-failed'));
    }
  }

  @override
  Future<Result<void>> deleteQuiz(String quizId) async {
    try {
      final uid = _authService.currentUser!.uid;
      final quizRef = _firestore.collection(FirestorePaths.quizzes).doc(quizId);
      final quizSnapshot = await quizRef.get();
      final quizData = quizSnapshot.data();
      if (quizData == null || quizData['ownerId'] != uid) {
        return const Err(NotFoundFailure('quiz-not-found'));
      }
      if (quizData['isActive'] == true) {
        return const Err(BusinessRuleFailure('cannot-delete-active-quiz'));
      }

      final batch = _firestore.batch();
      final questionsSnapshot = await quizRef.collection('questions').get();
      for (final doc in questionsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      // `answers` is owner-read-only — an unconstrained list query against a
      // resource-data-dependent rule is denied outright, so this must be
      // filtered the same way `loadQuizForEdit` is (see that method's
      // comment in quiz_builder_repository_impl.dart for why).
      final answersSnapshot = await quizRef
          .collection('answers')
          .where('ownerId', isEqualTo: uid)
          .get();
      for (final doc in answersSnapshot.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(quizRef);
      await batch.commit();
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'delete-quiz',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'delete-quiz-failed'));
    }
  }

  @override
  Future<Result<List<QuizAttemptCandidate>>>
  fetchQuizAttemptCandidates() async {
    try {
      final uid = _authService.currentUser!.uid;
      final ownSnapshot = await FirestorePaths.userDoc(_firestore, uid).get();
      final own = ownSnapshot.data() ?? const <String, dynamic>{};
      final dismissedIds = _stringSet(own['dismissedAttemptSolverIds']);
      final blockedIds = _stringSet(own['blockedUserIds']);

      final attempts = _firestore.collection(FirestorePaths.quizAttempts);
      final failedSnapshot = await attempts
          .where('targetId', isEqualTo: uid)
          .where('passed', isEqualTo: false)
          .get();
      if (failedSnapshot.docs.isEmpty) return const Ok([]);

      // A solver who's since matched with the viewer (passed on a retry,
      // or against a different quiz) already has a Chat thread — showing
      // them here too would be redundant and confusing.
      final matchedSnapshot = await attempts
          .where('targetId', isEqualTo: uid)
          .where('passed', isEqualTo: true)
          .where('status', isEqualTo: 'pendingReply')
          .get();
      final matchedSolverIds = matchedSnapshot.docs
          .map((d) => d.data()['solverId'] as String?)
          .whereType<String>()
          .toSet();

      // Keep only the most recent failed attempt per solver, and count how
      // many times each has tried.
      final latestBySolver = <String, QueryDocumentSnapshot<Map<String, dynamic>>>{};
      final attemptCounts = <String, int>{};
      for (final doc in failedSnapshot.docs) {
        final solverId = doc.data()['solverId'] as String?;
        if (solverId == null ||
            dismissedIds.contains(solverId) ||
            blockedIds.contains(solverId) ||
            matchedSolverIds.contains(solverId)) {
          continue;
        }
        attemptCounts[solverId] = (attemptCounts[solverId] ?? 0) + 1;
        final createdAt = doc.data()['createdAt'] as Timestamp?;
        final existing = latestBySolver[solverId];
        final existingCreatedAt = existing?.data()['createdAt'] as Timestamp?;
        if (existing == null ||
            (createdAt != null &&
                (existingCreatedAt == null ||
                    createdAt.compareTo(existingCreatedAt) > 0))) {
          latestBySolver[solverId] = doc;
        }
      }
      if (latestBySolver.isEmpty) return const Ok([]);

      final solverSnapshots = await Future.wait(
        latestBySolver.keys.map(
          (solverId) => FirestorePaths.userDoc(_firestore, solverId).get(),
        ),
      );

      final candidates = <QuizAttemptCandidate>[];
      for (final solverSnapshot in solverSnapshots) {
        final data = solverSnapshot.data();
        if (data == null) continue;
        final solverId = solverSnapshot.id;
        // No active quiz left to reciprocate against — nothing actionable,
        // so there's no point surfacing the card.
        final activeQuizId = data['activeQuizId'] as String? ?? '';
        if (activeQuizId.isEmpty) continue;

        final categoryIds = _stringList(data['activeQuizCategoryIds']);
        final candidate = mapUserDocToBrowseCandidate(
          uid: solverId,
          data: data,
          // Not a meaningful concept here (Attempts isn't ranked by shared
          // interests the way Discover is) — left at 0.
          commonCategoryCount: 0,
          categoryIds: categoryIds,
          activeQuizId: activeQuizId,
        );
        final createdAt =
            (latestBySolver[solverId]!.data()['createdAt'] as Timestamp?)
                ?.toDate() ??
            DateTime.now();
        candidates.add(
          QuizAttemptCandidate(
            candidate: candidate,
            attemptCount: attemptCounts[solverId] ?? 1,
            lastAttemptAt: createdAt,
          ),
        );
      }

      candidates.sort((a, b) => b.lastAttemptAt.compareTo(a.lastAttemptAt));
      return Ok(candidates);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'fetch-quiz-attempt-candidates',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'fetch-quiz-attempt-candidates-failed'),
      );
    }
  }

  @override
  Future<Result<void>> dismissAttemptCandidate(String solverUid) async {
    try {
      final uid = _authService.currentUser!.uid;
      await FirestorePaths.userDoc(_firestore, uid).set({
        'dismissedAttemptSolverIds': FieldValue.arrayUnion([solverUid]),
      }, SetOptions(merge: true));
      return const Ok(null);
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'dismiss-attempt-candidate',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'dismiss-attempt-candidate-failed'),
      );
    }
  }

  Set<String> _stringSet(Object? value) =>
      (value as List<dynamic>? ?? const []).map((e) => e.toString()).toSet();

  List<String> _stringList(Object? value) =>
      (value as List<dynamic>? ?? const []).map((e) => e.toString()).toList();
}
