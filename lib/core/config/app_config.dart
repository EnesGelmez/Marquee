import 'package:flutter_dotenv/flutter_dotenv.dart';

// Central configuration loader — reads .env for all secrets.
class AppConfig {
  AppConfig._();

  static String get tmdbApiKey =>
      dotenv.env['TMDB_API_KEY'] ?? '';

  static String get tmdbAccessToken =>
      dotenv.env['TMDB_ACCESS_TOKEN'] ?? '';

  static const String tmdbBaseUrl        = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl   = 'https://image.tmdb.org/t/p';
  static const String tmdbPosterW500     = '$tmdbImageBaseUrl/w500';
  static const String tmdbPosterW342     = '$tmdbImageBaseUrl/w342';
  static const String tmdbBackdropW780   = '$tmdbImageBaseUrl/w780';
  static const String tmdbBackdropOrig   = '$tmdbImageBaseUrl/original';
  static const String tmdbProfileW185    = '$tmdbImageBaseUrl/w185';

  static String posterUrl(String? path) =>
      path != null ? '$tmdbPosterW500$path' : '';

  static String backdropUrl(String? path, {bool original = false}) =>
      path != null
          ? '${original ? tmdbBackdropOrig : tmdbBackdropW780}$path'
          : '';

  static String profileUrl(String? path) =>
      path != null ? '$tmdbProfileW185$path' : '';
}
