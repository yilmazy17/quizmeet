import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/quiz_review.dart';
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

/// Long-pressing a message bubble — attaches it as the pending reply
/// shown above the composer; included on the next `ChatThreadSendRequested`
/// and cleared afterward (or via [ChatThreadQuoteCleared]).
class ChatThreadQuoteMessageRequested extends ChatThreadEvent {
  const ChatThreadQuoteMessageRequested(this.message);

  final ChatMessage message;

  @override
  List<Object?> get props => [message];
}

/// Tapping the quote action on a question in the "Quiz" tab — same
/// pending-quote mechanism as [ChatThreadQuoteMessageRequested], just
/// sourced from a quiz question's text instead of a prior message.
class ChatThreadQuoteQuestionRequested extends ChatThreadEvent {
  const ChatThreadQuoteQuestionRequested(this.question);

  final QuizReviewQuestion question;

  @override
  List<Object?> get props => [question];
}

class ChatThreadQuoteCleared extends ChatThreadEvent {
  const ChatThreadQuoteCleared();
}
