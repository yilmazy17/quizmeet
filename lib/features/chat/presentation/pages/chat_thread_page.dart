import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../routes.dart';
import '../../../../services/auth_service.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/domain/moderation_types.dart';
import '../../../../shared/widgets/report_modal.dart';
import '../../../browse/presentation/pages/candidate_profile_preview_page.dart';
import '../../domain/entities/chat_bucket.dart';
import '../bloc/chat_thread_bloc.dart';
import '../bloc/chat_thread_event.dart';
import '../bloc/chat_thread_state.dart';
import '../bloc/pending_chat_message.dart';

class ChatThreadPage extends StatelessWidget {
  const ChatThreadPage({super.key, required this.attemptId});

  final String attemptId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatThreadBloc>()..add(ChatThreadStarted(attemptId)),
      child: _ChatThreadView(attemptId: attemptId),
    );
  }
}

class _ChatThreadView extends StatefulWidget {
  const _ChatThreadView({required this.attemptId});

  final String attemptId;

  @override
  State<_ChatThreadView> createState() => _ChatThreadViewState();
}

class _ChatThreadViewState extends State<_ChatThreadView>
    with SingleTickerProviderStateMixin {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  late final _tabController = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadOlderMessagesNearTop);
  }

  void _loadOlderMessagesNearTop() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<ChatThreadBloc>().add(
        const ChatThreadOlderMessagesRequested(),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.removeListener(_loadOlderMessagesNearTop);
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _send(BuildContext context) {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatThreadBloc>().add(
      ChatThreadSendRequested(attemptId: widget.attemptId, text: text),
    );
    _textController.clear();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _reportUser(BuildContext context, String targetUserId) async {
    final submitted = await ReportModal.show(
      context,
      targetUserId: targetUserId,
      sourceScreen: ReportSource.chat,
      reportTypes: ReportType.values,
      chatId: widget.attemptId,
      afterSubmit: () => _requestUnmatch(context),
    );
    if (submitted == true && context.mounted) {
      _openChatList(context);
    }
  }

  Future<bool> _requestUnmatch(BuildContext context) async {
    final completion = Completer<bool>();
    context.read<ChatThreadBloc>().add(
      ChatThreadUnmatchRequested(widget.attemptId, completion: completion),
    );
    return completion.future;
  }

  void _openChatList(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    router.go(AppRoutePaths.homeChat);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.chatUnmatchSuccessMessage)));
  }

  Future<void> _confirmUnmatch(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.chatUnmatchConfirmTitle),
        content: Text(l10n.chatUnmatchConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.chatUnmatchAction,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final succeeded = await _requestUnmatch(context);
      if (succeeded && context.mounted) _openChatList(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentUid = sl<AuthService>().currentUser?.uid;

    return BlocConsumer<ChatThreadBloc, ChatThreadState>(
      listenWhen: (previous, current) =>
          (previous.messages.isEmpty ? null : previous.messages.last.id) !=
              (current.messages.isEmpty ? null : current.messages.last.id) ||
          previous.pendingMessages.length != current.pendingMessages.length ||
          previous.actionFailure != current.actionFailure,
      listener: (context, state) {
        if (state.messages.isNotEmpty || state.pendingMessages.isNotEmpty) {
          _scrollToBottom();
        }
        if (state.actionFailure != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        return Scaffold(
          appBar: AppBar(
            title: Text(detail?.counterparty.displayName ?? ''),
            actions: [
              if (detail != null)
                PopupMenuButton<_ChatAction>(
                  tooltip: l10n.chatOptionsTooltip,
                  enabled: !state.isUnmatching,
                  onSelected: (action) {
                    switch (action) {
                      case _ChatAction.report:
                        _reportUser(context, detail.counterparty.uid);
                      case _ChatAction.unmatch:
                        _confirmUnmatch(context);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _ChatAction.report,
                      child: Text(l10n.reportUserAction),
                    ),
                    PopupMenuItem(
                      value: _ChatAction.unmatch,
                      child: Text(
                        l10n.chatUnmatchAction,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: l10n.chatThreadChatTabLabel),
                Tab(text: l10n.chatThreadProfileTabLabel),
              ],
            ),
          ),
          body: SafeArea(
            child: state.isLoadingDetail
                ? const AppLoadingIndicator()
                : detail == null
                ? Center(child: Text(l10n.genericErrorTitle))
                : TabBarView(
                    controller: _tabController,
                    children: [
                      Column(
                        children: [
                          Expanded(
                            child:
                                state.messages.isEmpty &&
                                    state.pendingMessages.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                      ),
                                      child: Text(
                                        detail.bucket == ChatBucket.firstTouch
                                            ? l10n.chatFirstTouchHint
                                            : l10n.chatIncomingFirstTouchHint,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    controller: _scrollController,
                                    reverse: true,
                                    padding: const EdgeInsets.all(20),
                                    itemCount:
                                        state.messages.length +
                                        state.pendingMessages.length,
                                    itemBuilder: (context, index) {
                                      final itemCount =
                                          state.messages.length +
                                          state.pendingMessages.length;
                                      final chronologicalIndex =
                                          itemCount - 1 - index;
                                      if (chronologicalIndex <
                                          state.messages.length) {
                                        final message =
                                            state.messages[chronologicalIndex];
                                        return _MessageBubble(
                                          text: message.text,
                                          isMine:
                                              message.senderId == currentUid,
                                        );
                                      }
                                      final pending =
                                          state
                                              .pendingMessages[chronologicalIndex -
                                              state.messages.length];
                                      return _MessageBubble(
                                        text: pending.text,
                                        isMine: true,
                                        pendingStatus: pending.status,
                                      );
                                    },
                                  ),
                          ),
                          _Composer(
                            canSend: detail.canSend,
                            isSending: state.isSending,
                            controller: _textController,
                            onSend: () => _send(context),
                          ),
                        ],
                      ),
                      CandidateProfileBody(
                        candidate: detail.counterparty,
                        alreadyMatched: true,
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

enum _ChatAction { report, unmatch }

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.isMine,
    this.pendingStatus,
  });

  final String text;
  final bool isMine;

  /// Non-null only for a message this user just sent that hasn't been
  /// reconciled with the real `watchMessages` stream yet — `null` means
  /// it's an ordinary, already-confirmed message (no label shown).
  final PendingMessageStatus? pendingStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Column(
          crossAxisAlignment: isMine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.75,
              ),
              decoration: BoxDecoration(
                gradient: isMine ? brand.gradient : null,
                color: isMine ? null : brand.elevatedSurface,
                borderRadius: isMine
                    ? AppRadii.chatBubbleOut
                    : AppRadii.chatBubbleIn,
              ),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isMine
                      ? brand.onGradient
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            if (pendingStatus == PendingMessageStatus.sent)
              Padding(
                padding: const EdgeInsets.only(top: 3, right: 4),
                child: Text(
                  l10n.chatMessageSentLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: brand.muted),
                ),
              )
            else if (pendingStatus == PendingMessageStatus.failed)
              Padding(
                padding: const EdgeInsets.only(top: 3, right: 4),
                child: Text(
                  l10n.chatMessageFailedLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.canSend,
    required this.isSending,
    required this.controller,
    required this.onSend,
  });

  final bool canSend;
  final bool isSending;
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;

    if (!canSend) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          l10n.chatWaitingForReplyHint,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: brand.muted),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: InputDecoration(hintText: l10n.chatMessageHint),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: isSending ? null : onSend,
            icon: isSending
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
