import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';

/// A single compact tier in the 3-up "1 Month / 6 Months / 12 Months" row
/// shown at the top of every subscription paywall — distinct from
/// [PlanOptionCard] (`plan_option_card.dart`), which renders the one-time
/// credit packs (screens 4, 5) as a vertical list of full-width rows.
/// Tapping only changes which tile is [selected]; the screen's single
/// "Subscribe" button purchases whichever one that is.
class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.title,
    required this.priceLabel,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String priceLabel;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;

    return Material(
      color: Colors.transparent,
      borderRadius: AppRadii.card,
      child: InkWell(
        borderRadius: AppRadii.card,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: AppRadii.card,
            color: selected ? null : Theme.of(context).colorScheme.surface,
            border: Border.all(
              color: selected ? Colors.transparent : brand.border,
              width: selected ? 2 : 1.5,
            ),
            gradient: selected ? brand.gradient : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? brand.onGradient.withValues(alpha: 0.85)
                          : brand.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      priceLabel,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: selected
                            ? brand.onGradient
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (badge != null)
                Positioned(
                  top: -20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      gradient: brand.gradient,
                      borderRadius: AppRadii.pill,
                    ),
                    child: Text(
                      badge!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: brand.onGradient,
                        fontWeight: FontWeight.w800,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
