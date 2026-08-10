import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_quote.dart';
import '../../domain/entities/chat_thread_detail.dart';
import '../../domain/entities/quiz_review.dart';
import 'pending_chat_message.dart';

class ChatThreadState extends Equatable {
  const ChatThreadState({
    this.isLoadingDetail = true,
    this.detail,
    this.messages = const [],
    this.pendingMessages = const [],
    this.isSending = false,
    this.isLoadingOlderMessages = false,
    this.hasMoreMessages = true,
    this.isUnmatching = false,
    this.isUnmatched = false,
    this.loadFailure,
    this.actionFailure,
    this.quizReview,
    this.isLoadingQuizReview = false,
    this.quizReviewFailure,
    this.pendingQuote,
  });

  final bool isLoadingDetail;
  final ChatThreadDetail? detail;
  final List<ChatMessage> messages;

  /// Messages sent by this user that haven't shown up in [messages] (i.e.
  /// in the live RTDB stream) yet — rendered after [messages] so a send
  /// appears instantly instead of waiting for the round-trip. See
  /// `PendingChatMessage`.
  final List<PendingChatMessage> pendingMessages;

  final bool isSending;
  final bool isLoadingOlderMessages;
  final bool hasMoreMessages;
  final bool isUnmatching;
  final bool isUnmatched;
  final Failure? loadFailure;
  final Failure? actionFailure;

  /// Null until the "Quiz" tab has been opened at least once this session
  /// — see `ChatThreadQuizReviewRequested`.
  final QuizReview? quizReview;
  final bool isLoadingQuizReview;
  final Failure? quizReviewFailure;

  /// The message or quiz question about to be attached to the next sent
  /// message — shown as a preview above the composer, cleared once sent
  /// (or explicitly via `ChatThreadQuoteCleared`).
  final ChatQuote? pendingQuote;

  ChatThreadState copyWith({
    bool? isLoadingDetail,
    ChatThreadDetail? detail,
    List<ChatMessage>? messages,
    List<PendingChatMessage>? pendingMessages,
    bool? isSending,
    bool? isLoadingOlderMessages,
    bool? hasMoreMessages,
    bool? isUnmatching,
    bool? isUnmatched,
    Failure? loadFailure,
    Failure? actionFailure,
    bool clearActionFailure = false,
    QuizReview? quizReview,
    bool? isLoadingQuizReview,
    Failure? quizReviewFailure,
    bool clearQuizReviewFailure = false,
    ChatQuote? pendingQuote,
    bool clearPendingQuote = false,
  }) {
    return ChatThreadState(
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      detail: detail ?? this.detail,
      messages: messages ?? this.messages,
      pendingMessages: pendingMessages ?? this.pendingMessages,
      isSending: isSending ?? this.isSending,
      isLoadingOlderMessages:
          isLoadingOlderMessages ?? this.isLoadingOlderMessages,
      hasMoreMessages: hasMoreMessages ?? this.hasMoreMessages,
      isUnmatching: isUnmatching ?? this.isUnmatching,
      isUnmatched: isUnmatched ?? this.isUnmatched,
      loadFailure: loadFailure ?? this.loadFailure,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      quizReview: quizReview ?? this.quizReview,
      isLoadingQuizReview: isLoadingQuizReview ?? this.isLoadingQuizReview,
      quizReviewFailure: clearQuizReviewFailure
          ? null
          : (quizReviewFailure ?? this.quizReviewFailure),
      pendingQuote: clearPendingQuote
          ? null
          : (pendingQuote ?? this.pendingQuote),
    );
  }

  @override
  List<Object?> get props => [
    isLoadingDetail,
    detail,
    messages,
    pendingMessages,
    isSending,
    isLoadingOlderMessages,
    hasMoreMessages,
    isUnmatching,
    isUnmatched,
    loadFailure,
    actionFailure,
    quizReview,
    isLoadingQuizReview,
    quizReviewFailure,
    pendingQuote,
  ];
}
