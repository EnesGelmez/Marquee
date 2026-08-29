import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

extension ContextTheme on BuildContext {
  ThemeData get theme      => Theme.of(this);
  ColorScheme get colors   => Theme.of(this).colorScheme;
  TextTheme get textTheme  => Theme.of(this).textTheme;
  bool get isDark          => Theme.of(this).brightness == Brightness.dark;
  double get screenWidth   => MediaQuery.sizeOf(this).width;
  double get screenHeight  => MediaQuery.sizeOf(this).height;
  EdgeInsets get padding   => MediaQuery.paddingOf(this);
  EdgeInsets get viewInsets=> MediaQuery.viewInsetsOf(this);

  AppLocalizations get l   => AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
  Color get bgColor        => isDark ? AppColors.darkBackground     : AppColors.lightBackground;
  Color get surfaceColor   => isDark ? AppColors.darkSurface        : AppColors.lightSurface;
  Color get surfaceVarColor=> isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;
  Color get borderColor    => isDark ? AppColors.darkBorder         : AppColors.lightBorder;
  Color get textPrimary    => isDark ? AppColors.textPrimaryDark    : AppColors.textPrimaryLight;
  Color get textSecondary  => isDark ? AppColors.textSecondaryDark  : AppColors.textSecondaryLight;
  Color get textTertiary   => isDark ? AppColors.textTertiaryDark   : AppColors.textTertiaryLight;
  Color get accentColor    => isDark ? AppColors.accentDark         : AppColors.accentLight;
}

extension StringExt on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String truncate(int maxLength, {String ellipsis = '…'}) =>
      length > maxLength ? '${substring(0, maxLength)}$ellipsis' : this;
}

extension DoubleExt on double {
  String toRatingString() => toStringAsFixed(1);
}

extension DateTimeExt on DateTime {
  String get year4 => toString().substring(0, 4);
}

extension ColorExt on Color {
  Color withLightness(double lightness) {
    final hsl = HSLColor.fromColor(this);
    return hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();
  }

  // Returns a readable text color (black or white) based on luminance.
  Color get readableTextColor =>
      computeLuminance() > 0.4 ? Colors.black87 : Colors.white;
}
