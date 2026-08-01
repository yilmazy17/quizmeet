import 'package:equatable/equatable.dart';

import '../../../browse/domain/entities/browse_candidate.dart';
import 'chat_bucket.dart';

/// Everything `ChatThreadPage` needs: the counterparty's full profile
/// (reusing `BrowseCandidate`'s shape — same fields `CandidateProfilePreviewPage`
/// already renders, just with a real, unblurred photo since this is a
/// confirmed match) plus the viewer's role/bucket, which drive the
/// composer's enabled/disabled state.
class ChatThreadDetail extends Equatable {
  const ChatThreadDetail({
    required this.attemptId,
    required this.isSolver,
    required this.bucket,
    required this.counterparty,
  });

  final String attemptId;
  final bool isSolver;
  final ChatBucket bucket;
  final BrowseCandidate counterparty;

  /// Whether the viewer may send a message right now — false only while
  /// [bucket] is [ChatBucket.firstTouchPending] (the viewer already sent the
  /// opener and is waiting on a reply, regardless of solver/target role);
  /// everyone else can always send.
  bool get canSend => bucket != ChatBucket.firstTouchPending;

  @override
  List<Object?> get props => [attemptId, isSolver, bucket, counterparty];
}
