import 'package:equatable/equatable.dart';

import 'chat_message.dart';

class ChatMessagePage extends Equatable {
  const ChatMessagePage({required this.messages, required this.hasMore});

  final List<ChatMessage> messages;
  final bool hasMore;

  @override
  List<Object?> get props => [messages, hasMore];
}
