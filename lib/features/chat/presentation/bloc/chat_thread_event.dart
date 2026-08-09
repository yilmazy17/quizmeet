import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/chat_message_page.dart';
import '../../domain/entities/chat_thread_detail.dart';

sealed class ChatThreadEvent extends Equatable {
  const ChatThreadEvent();

  @override
  List<Object?> get props => [];
}

class ChatThreadStarted extends ChatThreadEvent {
  const ChatThreadStarted(this.attemptId);

  final String attemptId;

  @override
  List<Object?> get props => [attemptId];
}

class ChatThreadSendRequested extends ChatThreadEvent {
  const ChatThreadSendRequested({required this.attemptId, required this.text});

  final String attemptId;
  final String text;

  @override
  List<Object?> get props => [attemptId, text];
}

class ChatThreadUnmatchRequested extends ChatThreadEvent {
  const ChatThreadUnmatchRequested(this.attemptId, {required this.completion});

  final String attemptId;
  final Completer<bool> completion;

  @override
  List<Object?> get props => [attemptId];
}

/// Fed internally by `ChatThreadBloc`'s subscription to
/// `watchThreadDetail` — not dispatched from the UI. A `sealed` base can
/// only be extended within its own file, so these live here even though
/// they're implementation details of the bloc.
class ChatThreadDetailReceived extends ChatThreadEvent {
  const ChatThreadDetailReceived(this.result);

  final Result<ChatThreadDetail> result;

  @override
  List<Object?> get props => [result];
}

/// Fed internally by `ChatThreadBloc`'s subscription to `watchMessages`.
class ChatThreadMessagesReceived extends ChatThreadEvent {
  const ChatThreadMessagesReceived(this.result);

  final Result<ChatMessagePage> result;

  @override
  List<Object?> get props => [result];
}

class ChatThreadOlderMessagesRequested extends ChatThreadEvent {
  const ChatThreadOlderMessagesRequested();
}

/// Dispatched the first time the Chat thread's "Quiz" tab is opened —
/// fetched lazily rather than alongside `ChatThreadStarted` since most
/// visits to a thread never open it.
class ChatThreadQuizReviewRequested extends ChatThreadEvent {
  const ChatThreadQuizReviewRequested();
}
