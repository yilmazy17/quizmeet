import 'package:equatable/equatable.dart';

import '../../domain/entities/chat_quote.dart';

/// Where a locally-sent message is in its round-trip to the server.
enum PendingMessageStatus {
  /// The `sendChatMessage` Cloud Function call hasn't resolved yet.
  sending,

  /// The Cloud Function call resolved successfully — the bubble shows a
  /// small "Sent" label until the real message shows up in the
  /// `watchMessages` stream and this entry is dropped.
  sent,

  /// The Cloud Function call failed; shown with a "Failed to send" label
  /// instead. Kept in the list (rather than removed) so the attempt isn't
  /// silently lost from view.
  failed,
}

/// A message the current user just sent, rendered immediately instead of
/// waiting for it to round-trip through `watchMessages` (which only
/// reflects Realtime Database state *after* the `sendChatMessage` Cloud
/// Function has written it there) — the "message appears instantly, then
/// gets a small confirmation label" pattern common to chat apps.
///
/// Reconciled away by `ChatThreadBloc._onMessagesReceived` once a message
/// with matching text from this user shows up in the live stream, so it's
/// never rendered twice.
class PendingChatMessage extends Equatable {
  const PendingChatMessage({
    required this.localId,
    required this.text,
    required this.createdAt,
    required this.status,
    this.quote,
  });

  /// Client-generated, never sent to the server — just a stable key for
  /// this list entry and for finding it again to update its status.
  final String localId;

  final String text;
  final DateTime createdAt;
  final PendingMessageStatus status;
  final ChatQuote? quote;

  PendingChatMessage copyWith({PendingMessageStatus? status}) {
    return PendingChatMessage(
      localId: localId,
      text: text,
      createdAt: createdAt,
      status: status ?? this.status,
      quote: quote,
    );
  }

  @override
  List<Object?> get props => [localId, text, createdAt, status, quote];
}
