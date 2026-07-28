import 'package:flutter/material.dart';

import '../../core/theme/quizmeet_colors.dart';

/// The `.step-progress` segmented bar from the design system.
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({super.key, required this.current, required this.total});

  /// 0-indexed count of completed segments.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Row(
      children: List.generate(total, (index) {
        final done = index < current;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index == total - 1 ? 0 : 5),
            height: 5,
            decoration: BoxDecoration(
              color: done ? null : brand.border,
              gradient: done ? brand.gradient : null,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}
