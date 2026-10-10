import 'package:equatable/equatable.dart';

enum ChatQuoteKind { message, question }

/// Either a quoted prior chat message or a quoted quiz question (pulled
/// from the Chat thread's "Quiz" tab) attached to a message. See
/// `sendChatMessage`'s doc comment server-side — the display [text] is
/// always supplied by the sending client (it already has the source, an
/// already-rendered message or a `getMatchedQuizReview` question, in
/// memory) rather than re-derived server-side, so this only ever carries
/// what's needed to render it.
class ChatQuote extends Equatable {
  const ChatQuote({
    required this.kind,
    required this.text,
    this.senderId,
    this.sourceId,
  });

  final ChatQuoteKind kind;
  final String text;

  /// Only set for [ChatQuoteKind.message] — whose message is being quoted.
  final String? senderId;

  /// Stable id of the quoted message or quiz question. Older cached/server
  /// quotes may not have one, so consumers should retain a text fallback.
  final String? sourceId;

  @override
  List<Object?> get props => [kind, text, senderId, sourceId];
}
