import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/auth_service.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_quote.dart';
import '../../domain/repositories/chat_repository.dart';
import 'chat_thread_event.dart';
import 'chat_thread_state.dart';
import 'pending_chat_message.dart';

class ChatThreadBloc extends Bloc<ChatThreadEvent, ChatThreadState> {
  ChatThreadBloc(this._repository, this._authService)
    : super(const ChatThreadState()) {
    on<ChatThreadStarted>(_onStarted);
    on<ChatThreadSendRequested>(_onSendRequested);
    on<ChatThreadDetailReceived>(_onDetailReceived);
    on<ChatThreadMessagesReceived>(_onMessagesReceived);
    on<ChatThreadOlderMessagesRequested>(_onOlderMessagesRequested);
    on<ChatThreadUnmatchRequested>(_onUnmatchRequested);
    on<ChatThreadQuizReviewRequested>(_onQuizReviewRequested);
    on<ChatThreadQuoteMessageRequested>(_onQuoteMessageRequested);
    on<ChatThreadQuoteQuestionRequested>(_onQuoteQuestionRequested);
    on<ChatThreadQuoteCleared>(_onQuoteCleared);
  }

  final ChatRepository _repository;
  final AuthService _authService;
  StreamSubscription<dynamic>? _detailSubscription;
  StreamSubscription<dynamic>? _messagesSubscription;
  String? _attemptId;

  /// See `_onMessagesReceived`'s doc comment on why this exists instead of
  /// just checking `state.messages.isEmpty`.
  bool _hasReceivedLiveMessages = false;

  Future<void> _onStarted(
    ChatThreadStarted event,
    Emitter<ChatThreadState> emit,
  ) async {
    _attemptId = event.attemptId;
    // Paint whatever's on disk immediately — before Firestore/RTDB even
    // reply, even across an app restart — then let the live subscriptions
    // below take over for real. `isLoadingDetail` only stays true when
    // there's nothing cached to show meanwhile.
    final cachedDetail = _repository.readCachedThreadDetail(event.attemptId);
    final cachedMessages = _repository.readCachedMessages(event.attemptId);
    emit(
      state.copyWith(
        isLoadingDetail: cachedDetail == null,
        detail: cachedDetail,
        messages: cachedMessages,
      ),
    );
    // Opening the thread is the read receipt — fire-and-forget, a failure
    // here shouldn't block viewing the thread itself.
    unawaited(_repository.markThreadRead(event.attemptId));

    // Two independent live subscriptions rather than `emit.forEach` (which
    // only supports one stream per handler) — each just re-dispatches what
    // it receives as its own event, so both keep updating the same bloc
    // concurrently for as long as this page stays open.
    await _detailSubscription?.cancel();
    _detailSubscription = _repository
        .watchThreadDetail(event.attemptId)
        .listen((result) => add(ChatThreadDetailReceived(result)));

    await _messagesSubscription?.cancel();
    _messagesSubscription = _repository
        .watchMessages(event.attemptId)
        .listen((result) => add(ChatThreadMessagesReceived(result)));
  }

  void _onDetailReceived(
    ChatThreadDetailReceived event,
    Emitter<ChatThreadState> emit,
  ) {
    event.result.when(
      ok: (detail) =>
          emit(state.copyWith(isLoadingDetail: false, detail: detail)),
      err: (failure) =>
          emit(state.copyWith(isLoadingDetail: false, loadFailure: failure)),
    );
  }

  void _onMessagesReceived(
    ChatThreadMessagesReceived event,
    Emitter<ChatThreadState> emit,
  ) {
    event.result.when(
      ok: (page) {
        // Whether to adopt `page.hasMore` as-is used to be gated on
        // `state.messages.isEmpty`, back when the only way `state.messages`
        // could be non-empty before the first live snapshot was... it
        // couldn't. Now `_onStarted` pre-seeds `state.messages` from disk
        // cache for an instant paint, so that check would wrongly treat
        // the first *real* snapshot as "not first" and leave
        // `hasMoreMessages` stuck at its default. Track "first live
        // snapshot" explicitly instead.
        final isFirstLiveSnapshot = !_hasReceivedLiveMessages;
        _hasReceivedLiveMessages = true;
        final messagesById = {
          for (final message in state.messages) message.id: message,
          for (final message in page.messages) message.id: message,
        };
        final messages = messagesById.values.toList()..sort(_compareMessages);
        // Drop any pending (optimistic) message that this now shows as
        // having actually arrived — matched on text from this user,
        // created no earlier than the pending copy (with a little slack
        // for clock skew) so an old identical message already in history
        // can't falsely reconcile a brand-new send away before it lands.
        final myUid = _authService.currentUser?.uid;
        final remainingPending = state.pendingMessages.where((pending) {
          final arrived = messages.any(
            (m) =>
                m.senderId == myUid &&
                m.text == pending.text &&
                (m.createdAt == null ||
                    m.createdAt!.isAfter(
                      pending.createdAt.subtract(const Duration(seconds: 10)),
                    )),
          );
          return !arrived;
        }).toList();

        emit(
          state.copyWith(
            messages: messages,
            pendingMessages: remainingPending,
            hasMoreMessages: isFirstLiveSnapshot
                ? page.hasMore
                : state.hasMoreMessages,
          ),
        );
        // A message can arrive live while this thread is already open — the
        // read receipt from `_onStarted` only covers what existed at open
        // time, so without this, going back to the list right after would
        // still show it unread until the list itself gets tapped again.
        final attemptId = _attemptId;
        if (attemptId != null) unawaited(_repository.markThreadRead(attemptId));
      },
      err: (failure) => emit(state.copyWith(loadFailure: failure)),
    );
  }

  Future<void> _onOlderMessagesRequested(
    ChatThreadOlderMessagesRequested event,
    Emitter<ChatThreadState> emit,
  ) async {
    final attemptId = _attemptId;
    if (attemptId == null ||
        state.messages.isEmpty ||
        state.isLoadingOlderMessages ||
        !state.hasMoreMessages) {
      return;
    }

    emit(state.copyWith(isLoadingOlderMessages: true));
    final result = await _repository.loadOlderMessages(
      attemptId: attemptId,
      before: state.messages.first,
    );
    result.when(
      ok: (page) {
        final messagesById = {
          for (final message in state.messages) message.id: message,
          for (final message in page.messages) message.id: message,
        };
        final messages = messagesById.values.toList()..sort(_compareMessages);
        emit(
          state.copyWith(
            messages: messages,
            isLoadingOlderMessages: false,
            hasMoreMessages: page.hasMore,
          ),
        );
      },
      err: (failure) => emit(
        state.copyWith(isLoadingOlderMessages: false, loadFailure: failure),
      ),
    );
  }

  static int _compareMessages(ChatMessage a, ChatMessage b) {
    final timeComparison = (a.createdAt ?? DateTime(0)).compareTo(
      b.createdAt ?? DateTime(0),
    );
    return timeComparison != 0 ? timeComparison : a.id.compareTo(b.id);
  }

  Future<void> _onSendRequested(
    ChatThreadSendRequested event,
    Emitter<ChatThreadState> emit,
  ) async {
    final quote = state.pendingQuote;
    final pending = PendingChatMessage(
      localId: DateTime.now().microsecondsSinceEpoch.toString(),
      text: event.text,
      createdAt: DateTime.now(),
      status: PendingMessageStatus.sending,
      quote: quote,
    );
    // Shown immediately, before the network round-trip — the whole point
    // of the optimistic send. The quote preview above the composer clears
    // right away too, same as the text field itself.
    emit(
      state.copyWith(
        isSending: true,
        clearActionFailure: true,
        pendingMessages: [...state.pendingMessages, pending],
        clearPendingQuote: true,
      ),
    );

    final result = await _repository.sendMessage(
      attemptId: event.attemptId,
      text: event.text,
      quote: quote,
    );
    result.when(
      // `detail`/`canSend` update on their own via the live
      // `watchThreadDetail` subscription once the send commits — no manual
      // re-fetch needed here anymore. The pending entry itself is dropped
      // once `watchMessages` echoes it back (see `_onMessagesReceived`);
      // until then it just gets the "Sent" label.
      ok: (_) => emit(
        state.copyWith(
          isSending: false,
          pendingMessages: [
            for (final p in state.pendingMessages)
              if (p.localId == pending.localId)
                p.copyWith(status: PendingMessageStatus.sent)
              else
                p,
          ],
        ),
      ),
      err: (failure) => emit(
        state.copyWith(
          isSending: false,
          actionFailure: failure,
          pendingMessages: [
            for (final p in state.pendingMessages)
              if (p.localId == pending.localId)
                p.copyWith(status: PendingMessageStatus.failed)
              else
                p,
          ],
        ),
      ),
    );
  }

  Future<void> _onUnmatchRequested(
    ChatThreadUnmatchRequested event,
    Emitter<ChatThreadState> emit,
  ) async {
    emit(state.copyWith(isUnmatching: true, clearActionFailure: true));
    // The backend revokes RTDB access as part of unmatching. Stop listening
    // before that happens so the expected access revocation does not race
    // the successful callable response as a permission-denied stream error.
    await _messagesSubscription?.cancel();
    _messagesSubscription = null;
    final result = await _repository.unmatch(event.attemptId);
    result.when(
      ok: (_) {
        emit(state.copyWith(isUnmatching: false, isUnmatched: true));
        if (!event.completion.isCompleted) event.completion.complete(true);
      },
      err: (failure) {
        emit(state.copyWith(isUnmatching: false, actionFailure: failure));
        if (!event.completion.isCompleted) event.completion.complete(false);
        // The match is still active, so restore the listener that was
        // paused optimistically above.
        add(ChatThreadStarted(event.attemptId));
      },
    );
  }

  Future<void> _onQuizReviewRequested(
    ChatThreadQuizReviewRequested event,
    Emitter<ChatThreadState> emit,
  ) async {
    // Already loaded or in flight — the "Quiz" tab dispatches this every
    // time it's selected, not just the first time.
    if (state.quizReview != null || state.isLoadingQuizReview) return;
    final attemptId = _attemptId;
    if (attemptId == null) return;

    emit(
      state.copyWith(isLoadingQuizReview: true, clearQuizReviewFailure: true),
    );
    final result = await _repository.fetchQuizReview(attemptId);
    result.when(
      ok: (review) =>
          emit(state.copyWith(isLoadingQuizReview: false, quizReview: review)),
      err: (failure) => emit(
        state.copyWith(isLoadingQuizReview: false, quizReviewFailure: failure),
      ),
    );
  }

  void _onQuoteMessageRequested(
    ChatThreadQuoteMessageRequested event,
    Emitter<ChatThreadState> emit,
  ) {
    emit(
      state.copyWith(
        pendingQuote: ChatQuote(
          kind: ChatQuoteKind.message,
          text: event.message.text,
          senderId: event.message.senderId,
          sourceId: event.message.id,
        ),
      ),
    );
  }

  void _onQuoteQuestionRequested(
    ChatThreadQuoteQuestionRequested event,
    Emitter<ChatThreadState> emit,
  ) {
    emit(
      state.copyWith(
        pendingQuote: ChatQuote(
          kind: ChatQuoteKind.question,
          text: event.question.questionText,
          sourceId: event.question.questionId,
        ),
      ),
    );
  }

  void _onQuoteCleared(
    ChatThreadQuoteCleared event,
    Emitter<ChatThreadState> emit,
  ) {
    emit(state.copyWith(clearPendingQuote: true));
  }

  @override
  Future<void> close() async {
    await _detailSubscription?.cancel();
    await _messagesSubscription?.cancel();
    return super.close();
  }
}
