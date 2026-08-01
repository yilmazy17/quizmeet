import 'package:flutter/material.dart';

import '../../core/theme/quizmeet_colors.dart';

/// Drop-in [AppBar] replacement mirroring [AppBottomNavBar]'s premium
/// treatment — the brand gradient plus a gold edge, animated in/out — so a
/// subscriber's upgrade frames the whole screen top and bottom, not just
/// the nav bar. Falls back to a perfectly ordinary [AppBar] when
/// [isPremium] is false. Always builds the same widget structure (only the
/// `flexibleSpace` decoration and foreground colors change) so the
/// transition animates smoothly instead of jump-cutting between two
/// different app bar layouts.
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PremiumAppBar({super.key, required this.title, this.isPremium = false, this.actions});

  final String title;
  final bool isPremium;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final foreground = isPremium ? brand.onGradient : null;

    return AppBar(
      title: Text(
        title,
        style: foreground == null ? null : TextStyle(color: foreground, fontWeight: FontWeight.w700,fontSize: 22),
      ),
      backgroundColor: isPremium ? Colors.transparent : null,
      elevation: isPremium ? 0 : null,
      iconTheme: foreground == null ? null : IconThemeData(color: foreground),
      actionsIconTheme: foreground == null ? null : IconThemeData(color: foreground),
      flexibleSpace: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: isPremium ? brand.gradient : null,
          border: isPremium ? Border(bottom: BorderSide(color: brand.gold, width: 1.5)) : null,
        ),
      ),
      actions: actions,
    );
  }
}
