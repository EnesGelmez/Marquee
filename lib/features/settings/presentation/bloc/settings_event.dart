import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override List<Object?> get props => [];
}

class SettingsStarted extends SettingsEvent { const SettingsStarted(); }

class SettingsThemeChanged extends SettingsEvent {
  final ThemeMode mode;
  const SettingsThemeChanged(this.mode);
  @override List<Object?> get props => [mode];
}

class SettingsLanguageChanged extends SettingsEvent {
  final String languageCode;
  const SettingsLanguageChanged(this.languageCode);
  @override List<Object?> get props => [languageCode];
}
