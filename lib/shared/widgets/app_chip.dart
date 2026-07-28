import 'package:flutter/material.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/quizmeet_colors.dart';

/// A selectable pill chip, used for interests, gender/preference pickers,
/// and answer-option-style tag pickers throughout onboarding and the quiz
/// builder.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final theme = Theme.of(context);

    return Material(
      color: selected ? null : brand.elevatedSurface,
      borderRadius: AppRadii.pill,
      child: InkWell(
        borderRadius: AppRadii.pill,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            gradient: selected ? brand.gradient : null,
            borderRadius: AppRadii.pill,
            border: selected ? null : Border.all(color: brand.border, width: 1.5),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? brand.onGradient : theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
