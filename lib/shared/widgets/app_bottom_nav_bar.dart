import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/quizmeet_colors.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.iconAsset, required this.label, this.badgeCount});

  final String iconAsset;
  final String label;

  /// Shown as a small numbered badge on the icon when > 0 (e.g. unread
  /// chat count). Null/0 shows no badge.
  final int? badgeCount;
}

/// The 5-tab bottom nav shell (Browse/My Quizzes/Attempts/Chat/Profile) — SVG icons
/// use `currentColor` in their source so a single [ColorFilter] tints them
/// active/inactive instead of needing separate asset variants.
///
/// [isPremium] swaps the flat bar for the brand gradient plus a floating
/// gold crown badge — a subscriber sees this on every tab, not just
/// Profile. `RootShellPage` drives it from a live `watchStatus()` stream, so
/// it animates in/out the instant premium status actually changes, not just
/// on next app launch.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.isPremium = false,
  });

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isPremium;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    // On the gradient, `colorScheme.primary`/`brand.muted` don't reliably
    // contrast (they're tuned for a flat surface) — `onGradient` is the
    // pair already calibrated for text/icons on top of `brand.gradient`
    // elsewhere (paywall hero card, premium row icons).
    final activeColor = isPremium ? brand.onGradient : Theme.of(context).colorScheme.primary;
    // Higher than a typical "muted" opacity — legible against the busier
    // gradient background, where a faint tint reads as hard-to-see rather
    // than deliberately de-emphasized.
    final mutedColor = isPremium ? brand.onGradient.withValues(alpha: 0.82) : brand.muted;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            gradient: isPremium ? brand.gradient : null,
            color: isPremium ? null : brand.elevatedSurface,
            border: Border(top: BorderSide(color: isPremium ? brand.gold : brand.border, width: isPremium ? 1.5 : 1)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 60,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavTab(
                        item: items[i],
                        selected: i == currentIndex,
                        activeColor: activeColor,
                        mutedColor: mutedColor,
                        onTap: () => onTap(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -14,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedScale(
              scale: isPremium ? 1 : 0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: const _PremiumCrownBadge(),
            ),
          ),
        ),
      ],
    );
  }
}

/// The little gold-rimmed, glowing crown that floats above the bar's top
/// edge for premium subscribers — reuses the same crown asset as Profile's
/// premium row (`assets/paywall/icon_crown.svg`) so the "you're premium"
/// motif is consistent everywhere it shows up.
class _PremiumCrownBadge extends StatelessWidget {
  const _PremiumCrownBadge();

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Container(
      width: 43,
      height: 43,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: brand.gradient,
        shape: BoxShape.circle,
        border: Border.all(color: brand.gold, width: 1.5),
        boxShadow: [BoxShadow(color: brand.gold.withValues(alpha: 0.45), blurRadius: 10, spreadRadius: 1)],
      ),
      child: SvgPicture.asset(
        'assets/paywall/icon_crown.svg',
        width: 25,
        height: 25,
        colorFilter: ColorFilter.mode(brand.onGradient, BlendMode.srcIn),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.mutedColor,
    required this.onTap,
  });

  final AppBottomNavItem item;
  final bool selected;
  final Color activeColor;
  final Color mutedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : mutedColor;
    final badgeCount = item.badgeCount ?? 0;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset(
                item.iconAsset,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
              if (badgeCount > 0)
                Positioned(
                  right: -6,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    constraints: const BoxConstraints(minWidth: 15),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeCount > 9 ? '9+' : '$badgeCount',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onError,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: color, fontWeight: selected ? FontWeight.w800 : FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
