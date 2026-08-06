import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' hide Result;

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/firestore_paths.dart';
import '../../../../services/cloud_functions_service.dart';
import '../../../../shared/domain/user_photo.dart';
import '../../domain/entities/quiz_attempt_result.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/entities/quiz_to_solve.dart';
import '../../domain/entities/submitted_answer.dart';
import '../../domain/repositories/quiz_solve_repository.dart';

class QuizSolveRepositoryImpl implements QuizSolveRepository {
  QuizSolveRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirestorePaths.instance,
       _functions = functions ?? CloudFunctionsService.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;
  final _random = Random();

  @override
  Future<Result<QuizToSolve>> loadQuiz({
    required String targetId,
    required String targetDisplayName,
  }) async {
    try {
      final targetSnapshot = await FirestorePaths.userDoc(
        _firestore,
        targetId,
      ).get();
      final targetData = targetSnapshot.data();
      final activeQuizId = targetData?['activeQuizId'] as String?;
      if (activeQuizId == null || activeQuizId.isEmpty) {
        return const Err(NotFoundFailure('target-has-no-active-quiz'));
      }
      final targetPhotos = verifiedUserPhotosFromFirestore(
        targetData?['photos'],
      );

      final quizRef = _firestore
          .collection(FirestorePaths.quizzes)
          .doc(activeQuizId);
      final quizSnapshot = await quizRef.get();
      final quizData = quizSnapshot.data();
      if (quizData == null || quizData['isActive'] != true) {
        return const Err(NotFoundFailure('quiz-not-active'));
      }
      final threshold = (quizData['threshold'] as num?)?.toInt() ?? 1;

      final questionsSnapshot = await quizRef.collection('questions').get();
      if (questionsSnapshot.docs.isEmpty) {
        return const Err(NotFoundFailure('quiz-has-no-questions'));
      }

      final byCategory = <String, List<QuizQuestion>>{};
      for (final doc in questionsSnapshot.docs) {
        final data = doc.data();
        final question = QuizQuestion(
          id: doc.id,
          categoryId: data['categoryId'] as String? ?? '',
          subcategoryId: data['subcategoryId'] as String?,
          questionText: data['questionText'] as String? ?? '',
          options: (data['options'] as List<dynamic>? ?? const [])
              .map((o) => o.toString())
              .toList(),
        );
        byCategory.putIfAbsent(question.categoryId, () => []).add(question);
      }
      final picked = byCategory.values
          .map((questions) => questions[_random.nextInt(questions.length)])
          .toList();

      return Ok(
        QuizToSolve(
          quizId: activeQuizId,
          targetId: targetId,
          targetDisplayName: targetDisplayName,
          threshold: threshold,
          questions: picked,
          targetMainPhotoUrl: targetPhotos.isEmpty
              ? null
              : targetPhotos.first.url,
        ),
      );
    } on FirebaseException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'load-quiz',
          fallback: UnknownFailure(e.message ?? e.code),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'load-quiz-failed'));
    }
  }

  @override
  Future<Result<QuizAttemptResult>> submitAttempt({
    required String targetId,
    required List<SubmittedAnswer> answers,
  }) async {
    try {
      final callable = _functions.httpsCallable('submitQuizAttempt');
      final response = await callable.call<Map<String, dynamic>>({
        'targetId': targetId,
        'answers': answers
            .map(
              (a) => {
                'questionId': a.questionId,
                'selectedOptionIndex': a.selectedOptionIndex,
              },
            )
            .toList(),
      });
      final data = response.data;
      return Ok(
        QuizAttemptResult(
          attemptId: data['attemptId'] as String,
          passed: data['passed'] as bool,
          score: (data['score'] as num).toInt(),
          threshold: (data['threshold'] as num).toInt(),
          questionCount: (data['questionCount'] as num).toInt(),
        ),
      );
    } on FirebaseFunctionsException catch (e, st) {
      // Business-rule rejections (attempt-pending, max-attempts-reached,
      // cooldown-active, quiz-not-active, ...) arrive as failed-precondition
      // with the specific code carried in `message`.
      final code = e.message ?? e.code;
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'submit-quiz-attempt',
          fallback: BusinessRuleFailure(code),
        ),
      );
    } catch (e, st) {
      return Err(
        FriendlyError.from(e, st, context: 'submit-quiz-attempt-failed'),
      );
    }
  }
}
