import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../routes.dart';
import '../../../../services/auth_service.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/domain/moderation_types.dart';
import '../../../../shared/widgets/report_modal.dart';
import '../../../browse/presentation/pages/candidate_profile_preview_page.dart';
import '../../../quiz_builder/data/category_cache_service.dart';
import '../../../quiz_builder/domain/entities/category.dart';
import '../../domain/entities/chat_bucket.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_quote.dart';
import '../../domain/entities/quiz_review.dart';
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
  final Map<String, GlobalKey> _messageKeys = {};
  final Map<String, GlobalKey> _questionKeys = {};
  Timer? _focusTimer;
  String? _focusedMessageId;
  String? _focusedQuestionId;
  ChatQuote? _pendingFocusQuote;
  late final _tabController = TabController(length: 3, vsync: this)
    ..addListener(_onTabChanged);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadOlderMessagesNearTop);
  }

  void _onTabChanged() {
    // Fires repeatedly while a swipe/tap transition settles — harmless,
    // since the bloc handler no-ops once the review is loaded or loading.
    if (_tabController.index == 2) {
      context.read<ChatThreadBloc>().add(const ChatThreadQuizReviewRequested());
    }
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
    _focusTimer?.cancel();
    _scrollController.removeListener(_loadOlderMessagesNearTop);
    _scrollController.dispose();
    _tabController.removeListener(_onTabChanged);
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

  /// Quoting a question from the "Quiz" tab — attaches it as the pending
  /// quote (same mechanism as long-pressing a message) and jumps to the
  /// Chat tab so the user can write their message straight away.
  void _quoteQuestion(BuildContext context, QuizReviewQuestion question) {
    final l10n = AppLocalizations.of(context);
    context.read<ChatThreadBloc>().add(
      ChatThreadQuoteQuestionRequested(question),
    );
    _tabController.animateTo(0);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.chatQuoteQuestionAttachedMessage)),
      );
  }

  void _focusQuote(ChatQuote quote, ChatThreadState state) {
    _pendingFocusQuote = quote;
    if (quote.kind == ChatQuoteKind.question) {
      _tabController.animateTo(2);
      context.read<ChatThreadBloc>().add(const ChatThreadQuizReviewRequested());
      final questions = state.quizReview?.questions ?? const [];
      QuizReviewQuestion? target;
      for (final question in questions) {
        if ((quote.sourceId != null && question.questionId == quote.sourceId) ||
            (quote.sourceId == null && question.questionText == quote.text)) {
          target = question;
          break;
        }
      }
      if (target != null) {
        _pendingFocusQuote = null;
        _revealQuestion(target.questionId);
      }
      return;
    }

    _tabController.animateTo(0);
    ChatMessage? target;
    for (final message in state.messages.reversed) {
      if ((quote.sourceId != null && message.id == quote.sourceId) ||
          (quote.sourceId == null &&
              message.text == quote.text &&
              message.senderId == quote.senderId)) {
        target = message;
        break;
      }
    }
    if (target != null) {
      _pendingFocusQuote = null;
      _revealMessage(target.id);
    } else if (state.hasMoreMessages && !state.isLoadingOlderMessages) {
      context.read<ChatThreadBloc>().add(
        const ChatThreadOlderMessagesRequested(),
      );
    }
  }

  void _revealMessage(String id) {
    setState(() => _focusedMessageId = id);
    _reveal(_messageKeys[id]);
    _clearFocusLater();
  }

  void _revealQuestion(String id) {
    setState(() => _focusedQuestionId = id);
    _reveal(_questionKeys[id]);
    _clearFocusLater();
  }

  void _reveal(GlobalKey? key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = key?.currentContext;
      if (targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
        alignment: 0.35,
      );
    });
  }

  void _clearFocusLater() {
    _focusTimer?.cancel();
    _focusTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _focusedMessageId = null;
        _focusedQuestionId = null;
      });
    });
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
          (_pendingFocusQuote != null &&
              previous.messages.length != current.messages.length) ||
          (previous.messages.isEmpty ? null : previous.messages.last.id) !=
              (current.messages.isEmpty ? null : current.messages.last.id) ||
          previous.pendingMessages.length != current.pendingMessages.length ||
          previous.quizReview != current.quizReview ||
          previous.actionFailure != current.actionFailure,
      listener: (context, state) {
        if (_pendingFocusQuote == null &&
            (state.messages.isNotEmpty || state.pendingMessages.isNotEmpty)) {
          _scrollToBottom();
        }
        if (state.actionFailure != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.genericErrorTitle)));
        }
        final pendingFocus = _pendingFocusQuote;
        if (pendingFocus != null) _focusQuote(pendingFocus, state);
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
                Tab(text: l10n.chatThreadQuizTabLabel),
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
                                        return _SwipeToReply(
                                          key: _messageKeys.putIfAbsent(
                                            message.id,
                                            GlobalKey.new,
                                          ),
                                          isMine:
                                              message.senderId == currentUid,
                                          onReply: () => context
                                              .read<ChatThreadBloc>()
                                              .add(
                                                ChatThreadQuoteMessageRequested(
                                                  message,
                                                ),
                                              ),
                                          child: _MessageBubble(
                                            text: message.text,
                                            isMine:
                                                message.senderId == currentUid,
                                            quote: message.quote,
                                            quoteSenderLabel: _quoteSenderLabel(
                                              message.quote,
                                              currentUid,
                                              detail.counterparty.displayName,
                                              l10n,
                                            ),
                                            isFocused:
                                                _focusedMessageId == message.id,
                                            onQuoteTap: message.quote == null
                                                ? null
                                                : () => _focusQuote(
                                                    message.quote!,
                                                    state,
                                                  ),
                                            onLongPress: () => context
                                                .read<ChatThreadBloc>()
                                                .add(
                                                  ChatThreadQuoteMessageRequested(
                                                    message,
                                                  ),
                                                ),
                                          ),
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
                                        quote: pending.quote,
                                        quoteSenderLabel: _quoteSenderLabel(
                                          pending.quote,
                                          currentUid,
                                          detail.counterparty.displayName,
                                          l10n,
                                        ),
                                      );
                                    },
                                  ),
                          ),
                          if (state.pendingQuote != null)
                            _QuotePreviewBar(
                              quote: state.pendingQuote!,
                              senderLabel: _quoteSenderLabel(
                                state.pendingQuote,
                                currentUid,
                                detail.counterparty.displayName,
                                l10n,
                              )!,
                              onCancel: () => context
                                  .read<ChatThreadBloc>()
                                  .add(const ChatThreadQuoteCleared()),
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
                      _QuizReviewTab(
                        state: state,
                        isSolver: detail.isSolver,
                        counterpartyDisplayName:
                            detail.counterparty.displayName,
                        focusedQuestionId: _focusedQuestionId,
                        questionKeys: _questionKeys,
                        onQuoteQuestion: (question) =>
                            _quoteQuestion(context, question),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

/// Directional swipe-to-reply interaction. Incoming rows follow a rightward
/// drag, while the viewer's right-aligned rows follow a leftward drag so the
/// bubble always moves into the conversation instead of off-screen.
class _SwipeToReply extends StatefulWidget {
  const _SwipeToReply({
    super.key,
    required this.child,
    required this.onReply,
    required this.isMine,
  });

  final Widget child;
  final VoidCallback onReply;
  final bool isMine;

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply> {
  static const _triggerDistance = 56.0;
  static const _maximumDistance = 76.0;

  double _dragDistance = 0;
  bool _isDragging = false;
  bool _didHaptic = false;

  void _update(DragUpdateDetails details) {
    final directionalDelta = widget.isMine
        ? -details.delta.dx
        : details.delta.dx;
    final rawDistance = _dragDistance + directionalDelta;
    final distance = rawDistance.clamp(0.0, _maximumDistance);
    final crossed = distance >= _triggerDistance;
    if (crossed && !_didHaptic) {
      HapticFeedback.selectionClick();
      _didHaptic = true;
    } else if (!crossed) {
      _didHaptic = false;
    }
    setState(() => _dragDistance = distance);
  }

  void _finish() {
    final shouldReply = _dragDistance >= _triggerDistance;
    setState(() {
      _isDragging = false;
      _dragDistance = 0;
      _didHaptic = false;
    });
    if (shouldReply) widget.onReply();
  }

  void _cancel() {
    setState(() {
      _isDragging = false;
      _dragDistance = 0;
      _didHaptic = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_dragDistance / _triggerDistance).clamp(0.0, 1.0);
    return Stack(
      alignment: widget.isMine ? Alignment.centerRight : Alignment.centerLeft,
      children: [
        Positioned(
          left: widget.isMine ? null : 14,
          right: widget.isMine ? 14 : null,
          child: Opacity(
            opacity: progress,
            child: Transform.scale(
              scale: 0.75 + (progress * 0.25),
              child: Icon(
                Icons.reply_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => setState(() => _isDragging = true),
          onHorizontalDragUpdate: _update,
          onHorizontalDragEnd: (_) => _finish(),
          onHorizontalDragCancel: _cancel,
          child: AnimatedContainer(
            duration: _isDragging
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(
              widget.isMine ? -_dragDistance : _dragDistance,
              0,
              0,
            ),
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

enum _ChatAction { report, unmatch }

/// Display label for a quote's source — "Question" for a quoted quiz
/// question, or who sent the quoted message ("You" / the counterparty's
/// name) for a quoted message. Returns null when [quote] itself is null,
/// so call sites can pass it straight through as an optional param.
String? _quoteSenderLabel(
  ChatQuote? quote,
  String? currentUid,
  String counterpartyDisplayName,
  AppLocalizations l10n,
) {
  if (quote == null) return null;
  if (quote.kind == ChatQuoteKind.question) return l10n.chatQuoteQuestionLabel;
  return quote.senderId == currentUid
      ? l10n.chatQuoteYouLabel
      : counterpartyDisplayName;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.isMine,
    this.pendingStatus,
    this.quote,
    this.quoteSenderLabel,
    this.onLongPress,
    this.onQuoteTap,
    this.isFocused = false,
  });

  final String text;
  final bool isMine;

  /// Non-null only for a message this user just sent that hasn't been
  /// reconciled with the real `watchMessages` stream yet — `null` means
  /// it's an ordinary, already-confirmed message (no label shown).
  final PendingMessageStatus? pendingStatus;

  final ChatQuote? quote;
  final String? quoteSenderLabel;

  /// Attaches this message as the next pending quote — null (no gesture)
  /// for a still-sending pending message, since replying to your own
  /// not-yet-confirmed send doesn't make sense.
  final VoidCallback? onLongPress;
  final VoidCallback? onQuoteTap;
  final bool isFocused;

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
            GestureDetector(
              onLongPress: onLongPress,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.75,
                ),
                decoration: BoxDecoration(
                  gradient: isMine ? brand.gradient : null,
                  color: isMine ? null : brand.elevatedSurface,
                  borderRadius: isMine
                      ? AppRadii.chatBubbleOut
                      : AppRadii.chatBubbleIn,
                  border: isFocused
                      ? Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2.5,
                        )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (quote != null)
                      _QuoteChip(
                        quote: quote!,
                        senderLabel: quoteSenderLabel ?? '',
                        isMine: isMine,
                        onTap: onQuoteTap,
                      ),
                    Text(
                      text,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isMine
                            ? brand.onGradient
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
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

/// The quoted content shown *inside* a bubble, above its own text — same
/// "colored left bar + small label + snippet" language as
/// [_QuotePreviewBar], just tinted to sit on top of the bubble's own
/// background (gradient for mine, tinted surface for theirs) instead of
/// the composer's plain surface.
class _QuoteChip extends StatelessWidget {
  const _QuoteChip({
    required this.quote,
    required this.senderLabel,
    required this.isMine,
    this.onTap,
  });

  final ChatQuote quote;
  final String senderLabel;
  final bool isMine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final accentColor = isMine
        ? brand.onGradient
        : Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isMine
              ? Colors.white.withValues(alpha: 0.15)
              : brand.tintedSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border(left: BorderSide(color: accentColor, width: 2.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              senderLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              quote.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isMine
                    ? brand.onGradient.withValues(alpha: 0.85)
                    : brand.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The pending-reply preview above the composer — shown while
/// [ChatThreadState.pendingQuote] is set, with a way to cancel it before
/// sending.
class _QuotePreviewBar extends StatelessWidget {
  const _QuotePreviewBar({
    required this.quote,
    required this.senderLabel,
    required this.onCancel,
  });

  final ChatQuote quote;
  final String senderLabel;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: brand.elevatedSurface,
        borderRadius: AppRadii.listRow,
        border: Border(left: BorderSide(color: primary, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  senderLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  quote.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: brand.muted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: onCancel,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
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

/// The "Quiz" tab: the questions (and correct answers) for whichever quiz
/// was actually solved to create this match — `detail.isSolver` decides
/// which framing to show, since that's [counterpartyDisplayName]'s quiz
/// when true and the viewer's own quiz (solved by the counterparty) when
/// false. Fetched lazily by `_ChatThreadViewState._onTabChanged`; this
/// widget only ever renders whatever's already in [state].
class _QuizReviewTab extends StatefulWidget {
  const _QuizReviewTab({
    required this.state,
    required this.isSolver,
    required this.counterpartyDisplayName,
    required this.onQuoteQuestion,
    required this.questionKeys,
    required this.focusedQuestionId,
  });

  final ChatThreadState state;
  final bool isSolver;
  final String counterpartyDisplayName;
  final ValueChanged<QuizReviewQuestion> onQuoteQuestion;
  final Map<String, GlobalKey> questionKeys;
  final String? focusedQuestionId;

  @override
  State<_QuizReviewTab> createState() => _QuizReviewTabState();
}

class _QuizReviewTabState extends State<_QuizReviewTab> {
  List<Category>? _categories;

  @override
  void initState() {
    super.initState();
    sl<CategoryCacheService>().categories().then((categories) {
      if (mounted) setState(() => _categories = categories);
    });
  }

  String _categoryName(String categoryId, String locale) {
    final categories = _categories;
    if (categories == null) return categoryId;
    for (final category in categories) {
      if (category.id == categoryId) return category.localizedName(locale);
    }
    return categoryId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final locale = Localizations.localeOf(context).languageCode;
    final state = widget.state;
    final review = state.quizReview;

    if (review == null && state.isLoadingQuizReview) {
      return const Center(child: AppLoadingIndicator());
    }
    if (review == null && state.quizReviewFailure != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            l10n.genericErrorTitle,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: brand.muted),
          ),
        ),
      );
    }
    if (review == null || review.questions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            l10n.chatQuizReviewEmptyMessage,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: brand.muted),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: review.questions.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              widget.isSolver
                  ? l10n.chatQuizReviewSubtitleAsSolver(
                      widget.counterpartyDisplayName,
                    )
                  : l10n.chatQuizReviewSubtitleAsTarget(
                      widget.counterpartyDisplayName,
                    ),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: brand.muted),
            ),
          );
        }
        final question = review.questions[index - 1];
        return _QuizReviewQuestionCard(
          key: widget.questionKeys.putIfAbsent(
            question.questionId,
            GlobalKey.new,
          ),
          number: index,
          question: question,
          categoryName: _categoryName(question.categoryId, locale),
          isFocused: widget.focusedQuestionId == question.questionId,
          onQuote: () => widget.onQuoteQuestion(question),
        );
      },
    );
  }
}

class _QuizReviewQuestionCard extends StatelessWidget {
  const _QuizReviewQuestionCard({
    super.key,
    required this.number,
    required this.question,
    required this.categoryName,
    required this.onQuote,
    required this.isFocused,
  });

  final int number;
  final QuizReviewQuestion question;
  final String categoryName;
  final VoidCallback onQuote;
  final bool isFocused;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        borderColor: isFocused ? Theme.of(context).colorScheme.primary : null,
        borderRadius: AppRadii.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.chatQuizReviewQuestionNumber(number),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: brand.muted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    categoryName,
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: brand.muted),
                  ),
                ),
                IconButton(
                  onPressed: onQuote,
                  tooltip: l10n.chatQuoteQuestionAction,
                  iconSize: 18,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    Icons.format_quote,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              question.questionText,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            ...List.generate(question.options.length, (optionIndex) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _QuizReviewOption(
                  letter: String.fromCharCode(65 + optionIndex),
                  text: question.options[optionIndex],
                  isCorrect: optionIndex == question.correctOptionIndex,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Read-only option row — visually the same "lettered badge" language as
/// the quiz builder's editable option rows, but marking *the correct
/// answer* rather than a tap-to-select choice.
class _QuizReviewOption extends StatelessWidget {
  const _QuizReviewOption({
    required this.letter,
    required this.text,
    required this.isCorrect,
  });

  final String letter;
  final String text;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: brand.elevatedSurface,
        borderRadius: AppRadii.option,
        border: Border.all(
          color: isCorrect ? primary : brand.border,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: isCorrect ? brand.gradient : null,
              color: isCorrect ? null : brand.tintedSurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              letter,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isCorrect ? brand.onGradient : brand.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
          if (isCorrect) Icon(Icons.check_circle, color: primary, size: 20),
        ],
      ),
    );
  }
}
