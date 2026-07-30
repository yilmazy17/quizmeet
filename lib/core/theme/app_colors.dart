import 'package:flutter/material.dart';

/// Raw brand color values lifted from the TriviaMeet design system
/// (`quizmeet_design_system.html`), one set per CSS `:root` /
/// `html[data-theme="dark"]` block.
class AppColors {
  const AppColors._();

  static const light = AppColorSet(
    sunset: Color(0xFFE8752E),
    plum: Color(0xFF6E1F4A),
    ink: Color(0xFF2B1220),
    bg: Color(0xFFFFF9F5),
    surface: Color(0xFFFBEDE4),
    surface2: Color(0xFFFFFFFF),
    border: Color(0xFFF1E4DC),
    muted: Color(0xFF8C7A80),
    gold: Color(0xFFF2A93B),
    onGradient: Color(0xFFFFFFFF),
    bezel: Color(0xFF1B0F15),
    error: Color(0xFFC94545),
    onError: Color(0xFFFFFFFF),
  );

  static const dark = AppColorSet(
    sunset: Color(0xFFF0854A),
    plum: Color(0xFFB24E86),
    ink: Color(0xFFF7EEEA),
    bg: Color(0xFF1A0F14),
    surface: Color(0xFF241620),
    surface2: Color(0xFF2C1B27),
    border: Color(0xFF3A2530),
    muted: Color(0xFFB79AA3),
    gold: Color(0xFFF2B34D),
    onGradient: Color(0xFF1A0F14),
    bezel: Color(0xFF1B0F15),
    error: Color(0xFFE0707A),
    onError: Color(0xFF2B1220),
  );
}

class AppColorSet {
  const AppColorSet({
    required this.sunset,
    required this.plum,
    required this.ink,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.muted,
    required this.gold,
    required this.onGradient,
    required this.bezel,
    required this.error,
    required this.onError,
  });

  final Color sunset;
  final Color plum;
  final Color ink;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color muted;
  final Color gold;
  final Color onGradient;
  final Color bezel;
  final Color error;
  final Color onError;
}
