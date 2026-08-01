/// Where a thread shows up in `ChatListPage`, computed purely from the
/// underlying `quizAttempts` doc's `openedById`/`repliedAt` versus the
/// viewer's own uid — role-neutral: either the solver or the target may be
/// the one who messages first, matches aren't hidden from either side.
///
/// - Nobody's messaged yet -> [firstTouch] (either participant can send the
///   opening message).
/// - Viewer sent the opener, counterparty hasn't replied -> [firstTouchPending]
///   (must wait — enforced server-side by `sendChatMessage`).
/// - Counterparty sent the opener, viewer hasn't replied -> [incomingFirstTouch]
///   (viewer can always reply, no restriction).
/// - Once the counterparty (or viewer) has replied -> [chat], unrestricted
///   both ways.
enum ChatBucket { firstTouch, firstTouchPending, incomingFirstTouch, chat }
