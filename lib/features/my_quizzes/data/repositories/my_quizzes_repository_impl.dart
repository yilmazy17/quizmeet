import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../shared/domain/quiz_language.dart';
import '../../domain/entities/my_quiz_summary.dart';
import '../../domain/repositories/my_quizzes_repository.dart';

class MyQuizzesRepositoryImpl implements MyQuizzesRepository {
  MyQuizzesRepositoryImpl({
    required AuthService authService,
    FirebaseFirestore? firestore,
  }) : _authService = authService,
       _firestore = firestore ?? FirestorePaths.instance;

  final AuthService _authService;
  final FirebaseFirestore _firestore;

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
}
