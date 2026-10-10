import '../../../../core/utils/result.dart';
import '../entities/my_quiz_summary.dart';
import '../entities/quiz_attempt_candidate.dart';

abstract class MyQuizzesRepository {
  /// All of the current user's own quizzes (active and past), newest
  /// first. Written to disk cache on success (see [readCachedQuizzes]) —
  /// call sites decide when this is actually worth calling versus reading
  /// the cache instead.
  Future<Result<List<MyQuizSummary>>> fetchMyQuizzes();

  /// Whatever [fetchMyQuizzes] last wrote to disk — synchronous, so
  /// `MyQuizzesBloc` can paint it instantly on open (even across an app
  /// restart) without a network round trip. `null` if nothing's been
  /// cached yet (first-ever open on this device).
  List<MyQuizSummary>? readCachedQuizzes();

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
