import '../../../../core/utils/result.dart';
import '../entities/my_quiz_summary.dart';
import '../entities/quiz_attempt_candidate.dart';

abstract class MyQuizzesRepository {
  /// All of the current user's own quizzes (active and past), newest first.
  Future<Result<List<MyQuizSummary>>> fetchMyQuizzes();

  /// Makes [quizId] the user's active quiz, deactivating whatever was
  /// active before (a user may have at most one active quiz at a time).
  Future<Result<void>> activateQuiz(String quizId);

  /// Permanently deletes [quizId] and its questions/answers. Fails with a
  /// [BusinessRuleFailure] if it's currently the active quiz — activate a
  /// different quiz first.
  Future<Result<void>> deleteQuiz(String quizId);

  /// People who've tried and failed the viewer's quiz, most recent attempt
  /// first — see `QuizAttemptCandidate`. Excludes anyone already matched
  /// with the viewer (they belong in Chat, not here) or previously
  /// dismissed via [dismissAttemptCandidate]. Plain Firestore reads, no
  /// Cloud Function involved.
  Future<Result<List<QuizAttemptCandidate>>> fetchQuizAttemptCandidates();

  /// Hides [solverUid] from future [fetchQuizAttemptCandidates] calls — a
  /// direct write to the viewer's own `users/{uid}` doc (permitted
  /// unrestricted self-updates outside a few monetization fields; see
  /// `firestore.rules`), not a Cloud Function, since this carries no
  /// business logic beyond the viewer's own list preference.
  Future<Result<void>> dismissAttemptCandidate(String solverUid);
}
