import '../../../../core/utils/result.dart';
import '../entities/my_quiz_summary.dart';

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
}
