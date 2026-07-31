import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_thread_detail.dart';

class ChatThreadState extends Equatable {
  const ChatThreadState({
    this.isLoadingDetail = true,
    this.detail,
    this.messages = const [],
    this.isSending = false,
    this.loadFailure,
    this.actionFailure,
  });

  final bool isLoadingDetail;
  final ChatThreadDetail? detail;
  final List<ChatMessage> messages;
  final bool isSending;
  final Failure? loadFailure;
  final Failure? actionFailure;

  ChatThreadState copyWith({
    bool? isLoadingDetail,
    ChatThreadDetail? detail,
    List<ChatMessage>? messages,
    bool? isSending,
    Failure? loadFailure,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return ChatThreadState(
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      detail: detail ?? this.detail,
      messages: messages ?? this.messages,
      isSending: isSending ?? this.isSending,
      loadFailure: loadFailure ?? this.loadFailure,
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    );
  }

  @override
  List<Object?> get props => [isLoadingDetail, detail, messages, isSending, loadFailure, actionFailure];
}
