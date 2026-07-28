import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Brand color roles from the design system that don't map cleanly onto
/// Material 3's [ColorScheme] (the tinted vs. elevated surface distinction,
/// the sunset->plum brand gradient, the gold accent). Access via
/// `Theme.of(context).extension<QuizmeetColors>()!`.
@immutable
class QuizmeetColors extends ThemeExtension<QuizmeetColors> {
  const QuizmeetColors({
    required this.canvas,
    required this.tintedSurface,
    required this.elevatedSurface,
    required this.border,
    required this.muted,
    required this.gold,
    required this.onGradient,
    required this.gradient,
  });

  /// Page background (`--bg`).
  final Color canvas;

  /// Tinted card/list-row background (`--surface`).
  final Color tintedSurface;

  /// Pure elevated surface: inputs, nav bar, chips (`--surface-2`).
  final Color elevatedSurface;

  /// Hairline border color (`--border`).
  final Color border;

  /// Secondary/meta text color (`--muted`).
  final Color muted;

  /// Gold accent used for in-progress states (`--gold`).
  final Color gold;

  /// Text/icon color on top of [gradient] (`--on-gradient`).
  final Color onGradient;

  /// The signature sunset -> plum brand gradient.
  final Gradient gradient;

  static final light = QuizmeetColors(
    canvas: AppColors.light.bg,
    tintedSurface: AppColors.light.surface,
    elevatedSurface: AppColors.light.surface2,
    border: AppColors.light.border,
    muted: AppColors.light.muted,
    gold: AppColors.light.gold,
    onGradient: AppColors.light.onGradient,
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.light.sunset, AppColors.light.plum],
    ),
  );

  static final dark = QuizmeetColors(
    canvas: AppColors.dark.bg,
    tintedSurface: AppColors.dark.surface,
    elevatedSurface: AppColors.dark.surface2,
    border: AppColors.dark.border,
    muted: AppColors.dark.muted,
    gold: AppColors.dark.gold,
    onGradient: AppColors.dark.onGradient,
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.dark.sunset, AppColors.dark.plum],
    ),
  );

  @override
  QuizmeetColors copyWith({
    Color? canvas,
    Color? tintedSurface,
    Color? elevatedSurface,
    Color? border,
    Color? muted,
    Color? gold,
    Color? onGradient,
    Gradient? gradient,
  }) {
    return QuizmeetColors(
      canvas: canvas ?? this.canvas,
      tintedSurface: tintedSurface ?? this.tintedSurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      border: border ?? this.border,
      muted: muted ?? this.muted,
      gold: gold ?? this.gold,
      onGradient: onGradient ?? this.onGradient,
      gradient: gradient ?? this.gradient,
    );
  }

  @override
  QuizmeetColors lerp(ThemeExtension<QuizmeetColors>? other, double t) {
    if (other is! QuizmeetColors) return this;
    return QuizmeetColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      tintedSurface: Color.lerp(tintedSurface, other.tintedSurface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      onGradient: Color.lerp(onGradient, other.onGradient, t)!,
      gradient: Gradient.lerp(gradient, other.gradient, t)!,
    );
  }
}

extension QuizmeetColorsContext on BuildContext {
  QuizmeetColors get quizmeetColors =>
      Theme.of(this).extension<QuizmeetColors>()!;
}
