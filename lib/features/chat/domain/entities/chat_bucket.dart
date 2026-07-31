/// Where a thread shows up in `ChatListPage`, computed from the viewer's
/// role in the underlying `quizAttempts` doc plus `firstMessageAt`/
/// `repliedAt`:
///
/// - Solver, no message sent yet -> [firstTouch] (they pick this to send
///   the opening message).
/// - Solver, sent the opener, target hasn't replied -> [firstTouchPending]
///   (must wait — enforced server-side by `sendChatMessage`).
/// - Solver once the target has replied, or the target at any point after
///   the opener exists (they can always reply, no restriction) -> [chat].
enum ChatBucket { firstTouch, firstTouchPending, chat }
