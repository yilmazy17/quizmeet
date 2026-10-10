import 'package:equatable/equatable.dart';

import 'chat_quote.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.quote,
  });

  final String id;
  final String senderId;
  final String text;

  /// Briefly null for a doc whose `serverTimestamp()` hasn't resolved in
  /// the local snapshot yet — treat as "just now" for display ordering.
  final DateTime? createdAt;

  /// The prior message or quiz question this one is replying to/quoting,
  /// if any.
  final ChatQuote? quote;

  @override
  List<Object?> get props => [id, senderId, text, createdAt, quote];
}
