import 'package:flutter/material.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/quizmeet_colors.dart';

/// Generic tinted-surface container (`.card`, `.list-row` background) with
/// the design system's rounded corners. Use [AppRadii.card] for a plain
/// card, or pass a bubble-corner radius (e.g. [AppRadii.listRow]) via
/// [borderRadius] for list rows.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final radius = borderRadius ?? AppRadii.card;

    return Material(
      color: brand.tintedSurface,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
