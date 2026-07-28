import 'package:flutter/material.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/quizmeet_colors.dart';

/// The gradient "btn-primary" CTA used at the bottom of nearly every screen
/// in the design system. Pass [isLoading] to show an inline spinner and
/// disable taps while an async action (submit, save, sign-in, ...) is in
/// flight, instead of letting the button be tapped again.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final disabled = onPressed == null || isLoading;

    return Opacity(
      opacity: disabled && isLoading == false ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: brand.gradient, borderRadius: AppRadii.buttonPrimary),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppRadii.buttonPrimary,
            onTap: disabled ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13.5),
              child: Center(
                child: isLoading
                    ? SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: brand.onGradient),
                      )
                    : Text(
                        label,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: brand.onGradient),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
