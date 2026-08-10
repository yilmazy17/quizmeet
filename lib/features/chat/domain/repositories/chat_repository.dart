import '../../../../core/utils/result.dart';
import '../entities/chat_message.dart';
import '../entities/chat_message_page.dart';
import '../entities/chat_quote.dart';
import '../entities/chat_thread_detail.dart';
import '../entities/chat_thread_summary.dart';
import '../entities/quiz_review.dart';

abstract class ChatRepository {
  /// One-shot read of all of the current user's active matches (as solver
  /// or target), bucketed for `ChatListPage`. Expired/failed attempts are
  /// excluded — they've already dropped out of both Browse and Chat.
  Future<Result<List<ChatThreadSummary>>> fetchThreads();

  /// Live version of [fetchThreads] — re-emits on any relevant
  /// `quizAttempts` change (new match, first message sent, reply arrives),
  /// so the list and the bottom-tab unread badge never need a manual
  /// refresh.
  Stream<Result<List<ChatThreadSummary>>> watchThreads();

  /// Live thread detail (counterparty profile + bucket/`canSend`) — updates
  /// automatically when the counterparty sends the opener or replies,
  /// without the viewer needing to leave and reopen the thread.
  Stream<Result<ChatThreadDetail>> watchThreadDetail(String attemptId);

  /// Live-updating latest message page, oldest first.
  Stream<Result<ChatMessagePage>> watchMessages(String attemptId);

  /// Loads the next older page immediately before [before].
  Future<Result<ChatMessagePage>> loadOlderMessages({
    required String attemptId,
    required ChatMessage before,
  });

  /// Goes through the `sendChatMessage` Cloud Function, which enforces the
  /// first-touch/wait-for-reply rule server-side — never a direct Firestore
  /// write (see `firestore.rules`, which denies client writes here).
  /// [quote], when set, attaches a quoted prior message or quiz question —
  /// the function re-validates its shape but trusts the display text as
  /// given (see that function's doc comment).
  Future<Result<void>> sendMessage({
    required String attemptId,
    required String text,
    ChatQuote? quote,
  });

  /// Stamps the viewer's own `solverReadAt`/`targetReadAt` field with now —
  /// a direct Firestore write (not a Cloud Function), permitted by a
  /// narrowly-scoped rule that only lets a participant touch their own
  /// read-receipt field and nothing else on the doc.
  Future<Result<void>> markThreadRead(String attemptId);

  /// Ends the live match through the trusted backend. The attempt becomes
  /// a failed/cooldown attempt, so normal Browse attempt-limit rules apply.
  Future<Result<void>> unmatch(String attemptId);

  /// The quiz tied to this match (whichever side's quiz was solved to
  /// create it), questions and correct answers together — see
  /// `getMatchedQuizReview`'s doc comment for why this has to go through a
  /// Cloud Function rather than a direct Firestore read. Cached on disk
  /// (as well as in memory) and never refetched afterward, even across app
  /// restarts — the reviewed quiz is immutable once a match exists.
  Future<Result<QuizReview>> fetchQuizReview(String attemptId);

  /// Whatever's on disk for this thread right now — synchronous, so
  /// `ChatThreadBloc` can paint it the instant a thread opens, before
  /// [watchThreadDetail]'s first live snapshot arrives. `null` if nothing's
  /// been cached yet (e.g. this thread has never been opened on this
  /// device).
  ChatThreadDetail? readCachedThreadDetail(String attemptId);

  /// Same idea as [readCachedThreadDetail], for the last page [watchMessages]
  /// wrote to disk — empty if nothing's cached yet.
  List<ChatMessage> readCachedMessages(String attemptId);
}
