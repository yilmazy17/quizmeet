import '../../../../core/utils/result.dart';
import '../entities/quiz_attempt_result.dart';
import '../entities/quiz_to_solve.dart';
import '../entities/submitted_answer.dart';

abstract class QuizSolveRepository {
  /// Re-reads the target's current `activeQuizId` rather than trusting a
  /// value cached from Browse, since it may have changed since the browse
  /// list was fetched.
  Future<Result<QuizToSolve>> loadQuiz({required String targetId, required String targetDisplayName});

  /// Server-validated submission — see `submitQuizAttempt` (Cloud
  /// Functions). Never sends/receives the correct answer.
  Future<Result<QuizAttemptResult>> submitAttempt({required String targetId, required List<SubmittedAnswer> answers});
}
