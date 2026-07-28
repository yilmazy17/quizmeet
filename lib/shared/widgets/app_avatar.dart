import 'package:flutter/material.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/quizmeet_colors.dart';

/// The `bubble-avatar`: a gradient-filled bubble-corner square, showing
/// either an initial/emoji or an arbitrary [child] (e.g. a network photo
/// once photo reveal rules allow it).
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.label, this.child, this.size = 44});

  final String? label;
  final Widget? child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(gradient: brand.gradient, borderRadius: AppRadii.avatar),
      clipBehavior: Clip.antiAlias,
      child: child ??
          Text(
            label ?? '',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: brand.onGradient,
                  fontSize: size * 0.34,
                ),
          ),
    );
  }
}
