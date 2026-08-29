import 'package:dio/dio.dart';

import '../config/app_config.dart';

// Dio client pre-configured for TMDB v3. Uses Bearer token auth.
class TmdbApi {
  late final Dio _dio;

  TmdbApi() {
    _dio = Dio(BaseOptions(
      baseUrl:        AppConfig.tmdbBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Authorization': 'Bearer ${AppConfig.tmdbAccessToken}',
        'accept':        'application/json',
      },
    ));

    _dio.interceptors.addAll([
      _LoggingInterceptor(),
    ]);
  }

  // ── Search ───────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> searchMulti({
    required String query,
    int    page     = 1,
    String language = 'en-US',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/search/multi',
      queryParameters: {
        'query':    query,
        'page':     page,
        'language': language,
      },
    );
    return response.data!;
  }

  // ── Movie ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getMovieDetails(
    int id, {
    String language = 'en-US',
    String appendToResponse = 'credits',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movie/$id',
      queryParameters: {
        'language':            language,
        'append_to_response':  appendToResponse,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> getPopularMovies({
    int page = 1, String language = 'en-US',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/movie/popular',
      queryParameters: {'page': page, 'language': language},
    );
    return response.data!;
  }

  // ── TV ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getTvDetails(
    int id, {
    String language = 'en-US',
    String appendToResponse = 'credits',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/tv/$id',
      queryParameters: {
        'language':           language,
        'append_to_response': appendToResponse,
      },
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> getPopularTv({
    int page = 1, String language = 'en-US',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/tv/popular',
      queryParameters: {'page': page, 'language': language},
    );
    return response.data!;
  }

  // ── Trending ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getTrending({
    String mediaType  = 'all',
    String timeWindow = 'week',
    String language   = 'en-US',
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/trending/$mediaType/$timeWindow',
      queryParameters: {'language': language},
    );
    return response.data!;
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    assert(() {
      // Logs only in debug mode
      // ignore: avoid_print
      print('[TMDB] ${options.method} ${options.path}');
      return true;
    }());
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    assert(() {
      // ignore: avoid_print
      print('[TMDB ERROR] ${err.response?.statusCode} ${err.message}');
      return true;
    }());
    handler.next(err);
  }
}
