import 'package:flutter/material.dart';

import '../../core/theme/app_radii.dart';
import '../../core/theme/quizmeet_colors.dart';

/// The outlined "btn-secondary" style, used for things like OAuth
/// sign-in buttons where a solid gradient CTA would be too heavy.
class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final brand = context.quizmeetColors;
    final disabled = onPressed == null || isLoading;

    return Material(
      color: brand.elevatedSurface,
      borderRadius: AppRadii.input,
      child: InkWell(
        borderRadius: AppRadii.input,
        onTap: disabled ? null : onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            borderRadius: AppRadii.input,
            border: Border.all(color: brand.border, width: 1.5),
          ),
          child: isLoading
              ? const Center(
                  child: SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[leading!, const SizedBox(width: 9)],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    if (trailing != null) ...[const SizedBox(width: 9), trailing!],
                  ],
                ),
        ),
      ),
    );
  }
}
