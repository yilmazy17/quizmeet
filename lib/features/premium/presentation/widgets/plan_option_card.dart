import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';
import '../../domain/entities/purchasable_plan.dart';

/// A single selectable/tappable plan row — gradient border when
/// [highlighted] (the "best value"/recommended option), plain border
/// otherwise. Used by all 3 paywalls for their plan choices.
class PlanOptionCard extends StatelessWidget {
  const PlanOptionCard({
    super.key,
    required this.title,
    required this.plan,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.highlighted = false,
  });

  final String title;
  final String? subtitle;
  final PurchasablePlan plan;
  final String? badge;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: AppRadii.card,
      child: InkWell(
        borderRadius: AppRadii.card,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadii.card,
            border: Border.all(
              color: highlighted ? Colors.transparent : brand.border,
              width: highlighted ? 2 : 1.5,
            ),
            gradient: highlighted ? brand.gradient : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: highlighted ? brand.onGradient : null,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: highlighted
                                      ? brand.onGradient.withValues(alpha: 0.85)
                                      : brand.muted,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    plan.priceString,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: highlighted
                          ? brand.onGradient
                          : Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (badge != null)
                Positioned(
                  top: -20,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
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
