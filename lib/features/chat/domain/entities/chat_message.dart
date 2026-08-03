import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;

  /// Briefly null for a doc whose `serverTimestamp()` hasn't resolved in
  /// the local snapshot yet — treat as "just now" for display ordering.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, senderId, text, createdAt];
}
