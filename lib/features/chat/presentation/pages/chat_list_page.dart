import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/router/fade_page_route.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_loading_indicator.dart';
import '../../../../shared/widgets/app_primary_button.dart';
import '../../../../shared/widgets/premium_app_bar.dart';
import '../../../../shared/widgets/premium_status_builder.dart';
import '../../domain/entities/chat_thread_summary.dart';
import '../bloc/chat_list_bloc.dart';
import '../bloc/chat_list_event.dart';
import '../bloc/chat_list_state.dart';
import 'chat_thread_page.dart';

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatListBloc>()..add(const ChatListStarted()),
      child: const _ChatListView(),
    );
  }
}

class _ChatListView extends StatelessWidget {
  const _ChatListView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PremiumStatusBuilder(
      builder: (context, isPremium) => Scaffold(
        appBar: PremiumAppBar(title: l10n.chatTabLabel, isPremium: isPremium),
        body: SafeArea(
          child: BlocConsumer<ChatListBloc, ChatListState>(
            listenWhen: (previous, current) =>
                previous.threads != current.threads,
            listener: (context, state) {
              // Same warm-the-cache trick as Browse (see `browse_page.dart`)
              // — these photos are unblurred here, so avoiding a load gap on
              // tap matters just as much.
              for (final thread in state.threads) {
                final url = thread.counterpartyMainPhotoUrl;
                if (url != null) {
                  precacheImage(NetworkImage(url), context, onError: (_, _) {});
                }
              }
            },
            builder: (context, state) {
              if (state.isLoading && state.threads.isEmpty) {
                return const AppLoadingIndicator();
              }

              final Widget content;
              if (state.failure != null && state.threads.isEmpty) {
                content = _CenteredMessage(
                  title: l10n.genericErrorTitle,
                  action: AppPrimaryButton(
                    label: l10n.retryAction,
                    onPressed: () => context.read<ChatListBloc>().add(
                      const ChatListRefreshRequested(),
                    ),
                  ),
                );
              } else if (state.threads.isEmpty) {
                content = _CenteredMessage(
                  title: l10n.chatEmptyTitle,
                  subtitle: l10n.chatEmptySubtitle,
                );
              } else {
                content = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.firstTouch.isNotEmpty)
                      _Section(
                        title: l10n.chatFirstTouchSectionTitle,
                        threads: state.firstTouch,
                      ),
                    if (state.incomingFirstTouch.isNotEmpty)
                      _Section(
                        title: l10n.chatIncomingFirstTouchSectionTitle,
                        threads: state.incomingFirstTouch,
                      ),
                    if (state.firstTouchPending.isNotEmpty)
                      _Section(
                        title: l10n.chatFirstTouchPendingSectionTitle,
                        threads: state.firstTouchPending,
                      ),
                    if (state.openChats.isNotEmpty)
                      _Section(
                        title: l10n.chatOpenSectionTitle,
                        threads: state.openChats,
                      ),
                  ],
                );
              }

              // Always an `AlwaysScrollableScrollPhysics` list, even when
              // showing the empty/error message, so pull-to-refresh keeps
              // working — RefreshIndicator needs a scrollable descendant to
              // register the gesture, which a bare `Center` never gave it.
              return RefreshIndicator(
                onRefresh: () async => context.read<ChatListBloc>().add(
                  const ChatListRefreshRequested(),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (state.threads.isEmpty)
                        SizedBox(height: constraints.maxHeight, child: content)
                      else
                        content,
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: brand.muted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.threads});

  final String title;
  final List<ChatThreadSummary> threads;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: brand.muted),
          ),
          const SizedBox(height: 9),
          for (final thread in threads)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _ThreadRow(thread: thread),
            ),
        ],
      ),
    );
  }
}

// Keeps each row's Element (and its `Image.network`'s decode state) alive
// even when scrolled out of the ListView's viewport, and the live
// `watchThreads()` stream re-emitting a fresh-but-equivalent thread list
// doesn't blank the avatar either — same fix already applied to Profile's
// photo grid and the candidate photo gallery's `PageView` for the same
// "cached image still shows a blank frame on Element rebuild" symptom.
class _ThreadRow extends StatefulWidget {
  const _ThreadRow({required this.thread});

  final ChatThreadSummary thread;

  @override
  State<_ThreadRow> createState() => _ThreadRowState();
}

class _ThreadRowState extends State<_ThreadRow>
    with AutomaticKeepAliveClientMixin<_ThreadRow> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final thread = widget.thread;
    final l10n = AppLocalizations.of(context);
    final brand = context.quizmeetColors;
    final photoUrl = thread.counterpartyMainPhotoUrl;
    // `lastMessageText` is only ever null in the true `firstTouch` bucket —
    // every other bucket implies at least one message (the opener) already
    // exists, so this is the only fallback case needed.
    final subtitle = thread.lastMessageText ?? l10n.chatFirstTouchHint;
    final unread = thread.isUnread;

    return AppCard(
      borderRadius: AppRadii.listRow,
      onTap: () => Navigator.of(context).push(
        FadePageRoute(
          builder: (_) => ChatThreadPage(attemptId: thread.attemptId),
        ),
      ),
      child: Row(
        children: [
          AppAvatar(
            size: 44,
            label: thread.counterpartyDisplayName.isEmpty
                ? '?'
                : thread.counterpartyDisplayName.substring(0, 1).toUpperCase(),
            child: photoUrl == null
                ? null
                : Image.network(
                    photoUrl,
                    fit: BoxFit.cover,
                    width: 44,
                    height: 44,
                    gaplessPlayback: true,
                  ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  thread.counterpartyDisplayName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: unread ? FontWeight.w800 : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: unread
                        ? Theme.of(context).colorScheme.onSurface
                        : brand.muted,
                    fontWeight: unread ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
          if (unread) ...[
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(right: 9),
              decoration: BoxDecoration(
                gradient: brand.gradient,
                shape: BoxShape.circle,
              ),
            ),
          ],
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
