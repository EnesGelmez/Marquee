import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/constants.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<SettingsThemeChanged>(_onThemeChanged);
    on<SettingsLanguageChanged>(_onLanguageChanged);
  }

  Future<void> _onStarted(SettingsStarted _, Emitter<SettingsState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final themePref    = prefs.getString(AppConstants.keyThemeMode)    ?? 'system';
    final langPref     = prefs.getString(AppConstants.keyLanguageCode) ?? 'en';

    final themeMode = switch (themePref) {
      'light' => ThemeMode.light,
      'dark'  => ThemeMode.dark,
      _       => ThemeMode.system,
    };

    emit(state.copyWith(themeMode: themeMode, languageCode: langPref));
  }

  Future<void> _onThemeChanged(
    SettingsThemeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key   = switch (event.mode) {
      ThemeMode.light  => 'light',
      ThemeMode.dark   => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(AppConstants.keyThemeMode, key);
    emit(state.copyWith(themeMode: event.mode));
  }

  Future<void> _onLanguageChanged(
    SettingsLanguageChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLanguageCode, event.languageCode);
    emit(state.copyWith(languageCode: event.languageCode));
  }
}
