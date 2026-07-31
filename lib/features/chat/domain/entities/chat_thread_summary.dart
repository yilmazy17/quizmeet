import 'package:equatable/equatable.dart';

import 'chat_bucket.dart';

/// One row in the chat list — a passed `quizAttempts` doc viewed from the
/// current user's side.
class ChatThreadSummary extends Equatable {
  const ChatThreadSummary({
    required this.attemptId,
    required this.counterpartyUid,
    required this.counterpartyDisplayName,
    required this.counterpartyMainPhotoUrl,
    required this.bucket,
    required this.isSolver,
    required this.updatedAt,
    required this.isUnread,
    this.lastMessageText,
  });

  final String attemptId;
  final String counterpartyUid;
  final String counterpartyDisplayName;
  final String? counterpartyMainPhotoUrl;
  final ChatBucket bucket;

  /// The viewer's role in this match — true if they solved the
  /// counterparty's quiz, false if the counterparty solved theirs.
  final bool isSolver;

  /// `lastMessageAt` if a message exists, else the attempt's `createdAt` —
  /// used to sort/display recency without a separate "no activity yet"
  /// special case.
  final DateTime updatedAt;

  /// True when the last message wasn't sent by the viewer and arrived
  /// after the viewer's own `solverReadAt`/`targetReadAt` timestamp (or
  /// there is no read timestamp yet) — see `ChatRepositoryImpl`.
  final bool isUnread;

  final String? lastMessageText;

  @override
  List<Object?> get props => [
        attemptId,
        counterpartyUid,
        counterpartyDisplayName,
        counterpartyMainPhotoUrl,
        bucket,
        isSolver,
        updatedAt,
        isUnread,
        lastMessageText,
      ];
}
