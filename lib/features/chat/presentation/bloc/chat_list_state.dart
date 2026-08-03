import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/chat_bucket.dart';
import '../../domain/entities/chat_thread_summary.dart';

class ChatListState extends Equatable {
  const ChatListState({
    this.isLoading = false,
    this.threads = const [],
    this.failure,
  });

  final bool isLoading;
  final List<ChatThreadSummary> threads;
  final Failure? failure;

  List<ChatThreadSummary> get firstTouch =>
      threads.where((t) => t.bucket == ChatBucket.firstTouch).toList();

  List<ChatThreadSummary> get firstTouchPending =>
      threads.where((t) => t.bucket == ChatBucket.firstTouchPending).toList();

  List<ChatThreadSummary> get incomingFirstTouch =>
      threads.where((t) => t.bucket == ChatBucket.incomingFirstTouch).toList();

  List<ChatThreadSummary> get openChats =>
      threads.where((t) => t.bucket == ChatBucket.chat).toList();

  ChatListState copyWith({
    bool? isLoading,
    List<ChatThreadSummary>? threads,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ChatListState(
      isLoading: isLoading ?? this.isLoading,
      threads: threads ?? this.threads,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => [isLoading, threads, failure];
}
