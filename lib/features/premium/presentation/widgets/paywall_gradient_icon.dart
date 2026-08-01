import 'package:flutter/material.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/quizmeet_colors.dart';

/// The gradient badge icon shown at the top of every paywall sheet's
/// content, just below its close button.
class PaywallGradientIcon extends StatelessWidget {
  const PaywallGradientIcon({super.key, required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(gradient: brand.gradient, borderRadius: AppRadii.avatar),
      child: Icon(icon, color: brand.onGradient, size: 28),
    );
  }
}
