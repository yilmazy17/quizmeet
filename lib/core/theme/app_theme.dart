import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_radii.dart';
import 'quizmeet_colors.dart';

/// Builds the app's light/dark [ThemeData] from the TriviaMeet design system:
/// Baloo 2 for display/headline/title text, Plus Jakarta Sans for the rest,
/// brand colors mapped onto a Material 3 [ColorScheme] plus the
/// [QuizmeetColors] extension for the roles that don't fit.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light, AppColors.light, QuizmeetColors.light);

  static ThemeData get dark => _build(Brightness.dark, AppColors.dark, QuizmeetColors.dark);

  static ThemeData _build(
    Brightness brightness,
    AppColorSet colors,
    QuizmeetColors brandColors,
  ) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.sunset,
      onPrimary: colors.onGradient,
      primaryContainer: colors.sunset,
      onPrimaryContainer: colors.onGradient,
      secondary: colors.plum,
      onSecondary: colors.onGradient,
      secondaryContainer: colors.plum,
      onSecondaryContainer: colors.onGradient,
      tertiary: colors.gold,
      onTertiary: colors.ink,
      error: colors.error,
      onError: colors.onError,
      surface: colors.bg,
      onSurface: colors.ink,
      surfaceContainerHighest: colors.surface,
      surfaceContainer: colors.surface,
      surfaceBright: colors.surface2,
      onSurfaceVariant: colors.muted,
      outline: colors.border,
      outlineVariant: colors.border,
      inverseSurface: colors.ink,
      onInverseSurface: colors.bg,
      inversePrimary: colors.sunset,
      shadow: Colors.black,
      scrim: Colors.black,
    );

    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );
    final headingStyle = GoogleFonts.baloo2TextTheme().apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );
    final textTheme = baseTextTheme.copyWith(
      displayLarge: headingStyle.displayLarge?.copyWith(fontWeight: FontWeight.w700),
      displayMedium: headingStyle.displayMedium?.copyWith(fontWeight: FontWeight.w700),
      displaySmall: headingStyle.displaySmall?.copyWith(fontWeight: FontWeight.w700),
      headlineLarge: headingStyle.headlineLarge?.copyWith(fontWeight: FontWeight.w700),
      headlineMedium: headingStyle.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
      headlineSmall: headingStyle.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: headingStyle.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: headingStyle.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: brandColors.canvas,
      textTheme: textTheme,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      extensions: [brandColors],
      appBarTheme: AppBarTheme(
        backgroundColor: brandColors.elevatedSurface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: brandColors.tintedSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brandColors.elevatedSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: brandColors.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: brandColors.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: brandColors.muted),
      ),
      dividerTheme: DividerThemeData(color: brandColors.border, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: colorScheme.primary),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonPrimary),
          padding: const EdgeInsets.symmetric(vertical: 14),
          textStyle: textTheme.titleMedium,
        ),
      ),
    );
  }
}
