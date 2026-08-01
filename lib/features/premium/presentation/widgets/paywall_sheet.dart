import 'package:flutter/material.dart';

import '../../../../core/theme/quizmeet_colors.dart';

/// Presents [builder] as a bottom sheet that opens from below and covers the
/// entire screen (down to the status bar) — the shared presentation for
/// every premium paywall (screens 1-6): photo unlock, daily-limit, retry,
/// and the three one-time/subscription credit screens. Replaces the earlier
/// pattern of pushing each paywall as its own full [Scaffold] page.
///
/// Every call site lives inside `RootShellPage`'s `StatefulShellRoute`
/// branches, so the *nearest* Navigator is the branch's nested one, scoped
/// to the Scaffold's `body` — its Overlay sits above `bottomNavigationBar`,
/// not over it. `useRootNavigator: true` inserts the sheet into the app's
/// root Navigator instead, so it renders over the whole screen, including
/// the persistent bottom nav bar.
Future<T?> showPaywallSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.quizmeetColors.canvas,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) => FractionallySizedBox(
      heightFactor: 1,
      child: builder(sheetContext),
    ),
  );
}
