import 'package:flutter/material.dart';

import '../../../../core/theme/quizmeet_colors.dart';

/// A single "✓ benefit text" checklist row, used by every paywall sheet's
/// benefit list.
class PaywallBenefitRow extends StatelessWidget {
  const PaywallBenefitRow({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: brand.gradient,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(Icons.check, size: 12, color: brand.onGradient),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
