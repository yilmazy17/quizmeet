import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's theme/language overrides on-device (not synced to
/// Firestore — this is display preference, not account data). Read
/// synchronously at app boot from an already-awaited [SharedPreferences]
/// instance (see `setupInjector`), so [SettingsCubit] never needs a loading
/// state for its initial value.
class SettingsService {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'settings_theme_mode';
  static const _languageCodeKey = 'settings_language_code';

  /// Falls back to [ThemeMode.system] for a missing/unrecognized value —
  /// covers both "never set" and a future removed enum value.
  ThemeMode readThemeMode() {
    switch (_prefs.getString(_themeModeKey)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> writeThemeMode(ThemeMode mode) => _prefs.setString(_themeModeKey, mode.name);

  /// Null means "follow the device locale" — [MaterialApp.locale] already
  /// treats a null value that way, so this doesn't need its own sentinel.
  Locale? readLocale() {
    final code = _prefs.getString(_languageCodeKey);
    return code == null ? null : Locale(code);
  }

  Future<void> writeLocale(Locale? locale) =>
      locale == null ? _prefs.remove(_languageCodeKey) : _prefs.setString(_languageCodeKey, locale.languageCode);
}
