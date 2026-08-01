import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'services/settings_service.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.themeMode, required this.locale});

  final ThemeMode themeMode;

  /// Null means "follow the device locale".
  final Locale? locale;

  @override
  List<Object?> get props => [themeMode, locale];
}

/// App-composition-root cubit for the theme/language override Profile
/// exposes — lives here (not under any one feature) for the same reason
/// [AppGateCubit] does: it's app-wide state, not scoped to a feature.
/// Created once in `QuizmeetApp`'s `initState` and provided above
/// `MaterialApp.router`, whose `themeMode`/`locale` read straight from
/// [state] so a change takes effect immediately, no restart needed.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._service)
      : super(SettingsState(themeMode: _service.readThemeMode(), locale: _service.readLocale()));

  final SettingsService _service;

  void setThemeMode(ThemeMode mode) {
    emit(SettingsState(themeMode: mode, locale: state.locale));
    _service.writeThemeMode(mode);
  }

  void setLocale(Locale? locale) {
    emit(SettingsState(themeMode: state.themeMode, locale: locale));
    _service.writeLocale(locale);
  }
}
