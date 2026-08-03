import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/result.dart';
import '../../domain/entities/chat_thread_summary.dart';
import '../../domain/repositories/chat_repository.dart';
import 'chat_list_event.dart';
import 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  ChatListBloc(this._repository) : super(const ChatListState()) {
    on<ChatListStarted>(_onStarted);
    on<ChatListRefreshRequested>(_onRefresh);
  }

  final ChatRepository _repository;

  Future<void> _onStarted(
    ChatListStarted event,
    Emitter<ChatListState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearFailure: true));
    // Live for the lifetime of this bloc — a new match, a first message, or
    // a reply all update the list (and the bottom-tab badge that also
    // reads this) without a manual pull-to-refresh.
    await emit.forEach<Result<List<ChatThreadSummary>>>(
      _repository.watchThreads(),
      onData: (result) => result.when(
        ok: (threads) => state.copyWith(threads: threads, isLoading: false),
        err: (failure) => state.copyWith(isLoading: false, failure: failure),
      ),
    );
  }

  Future<void> _onRefresh(
    ChatListRefreshRequested event,
    Emitter<ChatListState> emit,
  ) async {
    // Belt-and-suspenders pull-to-refresh on top of the live stream above —
    // mostly redundant now, kept as a familiar affordance and a way to
    // surface a fresh error/retry if the live listener itself errored.
    emit(state.copyWith(isLoading: true, clearFailure: true));
    final result = await _repository.fetchThreads();
    result.when(
      ok: (threads) => emit(state.copyWith(threads: threads, isLoading: false)),
      err: (failure) =>
          emit(state.copyWith(isLoading: false, failure: failure)),
    );
  }
}
