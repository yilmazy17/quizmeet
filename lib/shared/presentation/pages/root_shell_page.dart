import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injector.dart';
import '../../../core/utils/result.dart';
import '../../../features/chat/domain/entities/chat_thread_summary.dart';
import '../../../features/chat/domain/repositories/chat_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../widgets/app_bottom_nav_bar.dart';

/// Bottom-tab shell around the 4 top-level destinations. Each branch keeps
/// its own navigation stack via [StatefulNavigationShell] (an
/// `IndexedStack` under the hood), so switching tabs doesn't reset e.g.
/// Browse's scroll position or an open filter sheet.
class RootShellPage extends StatefulWidget {
  const RootShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<RootShellPage> createState() => _RootShellPageState();
}

class _RootShellPageState extends State<RootShellPage> {
  // Created once and reused for this shell's lifetime (this widget only
  // ever mounts once the app gate reaches `ready`, i.e. per signed-in
  // session) — creating it fresh in `build` instead would tear down and
  // recreate the underlying Firestore listeners on every rebuild (e.g.
  // every tab switch), flashing the badge back to zero each time.
  late final Stream<Result<List<ChatThreadSummary>>> _threadsStream = sl<ChatRepository>().watchThreads();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: StreamBuilder<Result<List<ChatThreadSummary>>>(
        stream: _threadsStream,
        builder: (context, snapshot) {
          final unreadCount =
              snapshot.data?.when(ok: (threads) => threads.where((t) => t.isUnread).length, err: (_) => 0) ?? 0;

          return AppBottomNavBar(
            currentIndex: widget.navigationShell.currentIndex,
            onTap: (index) => widget.navigationShell
                .goBranch(index, initialLocation: index == widget.navigationShell.currentIndex),
            items: [
              AppBottomNavItem(iconAsset: 'assets/browse/tab-browse.svg', label: l10n.browsePageTitle),              
              AppBottomNavItem(iconAsset: 'assets/my-quizzes/tab-quizzes.svg', label: l10n.myQuizzesTabLabel),
              AppBottomNavItem(
                iconAsset: 'assets/chat/tab-chat.svg',
                label: l10n.chatTabLabel,
                badgeCount: unreadCount,
              ),
              AppBottomNavItem(iconAsset: 'assets/profile/tab-profile.svg', label: l10n.profileTabLabel),
            ],
          );
        },
      ),
    );
  }
}
