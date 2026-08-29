import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final String    languageCode;

  const SettingsState({
    this.themeMode    = ThemeMode.system,
    this.languageCode = 'en',
  });

  SettingsState copyWith({ThemeMode? themeMode, String? languageCode}) =>
      SettingsState(
        themeMode:    themeMode    ?? this.themeMode,
        languageCode: languageCode ?? this.languageCode,
      );

  @override
  List<Object?> get props => [themeMode, languageCode];
}
