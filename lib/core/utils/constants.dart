// App-wide constants.
abstract final class AppConstants {
  static const String appName    = 'Marquee';
  static const String dbName     = 'marquee.db';
  static const int    dbVersion  = 1;

  // SharedPreferences keys
  static const String keyThemeMode       = 'theme_mode';
  static const String keyLanguageCode    = 'language_code';
  static const String keyOnboardingDone  = 'onboarding_done';
  static const String keyAppIconVariant  = 'app_icon_variant';

  // TMDB search debounce
  static const Duration searchDebounce = Duration(milliseconds: 400);

  // Animation durations
  static const Duration animFast   = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 300);
  static const Duration animSlow   = Duration(milliseconds: 500);

  // Pagination
  static const int tmdbPageSize = 20;

  // Collection limits
  static const int maxCollectionNameLength = 50;
  static const int maxNotesLength          = 1000;

  // Score bounds
  static const double minScore = 0.0;
  static const double maxScore = 10.0;
}
