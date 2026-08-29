import '../../../core/network/tmdb_api.dart';
import '../../models/tmdb/tmdb_media_result.dart';
import '../../models/tmdb/tmdb_movie_detail.dart';
import '../../models/tmdb/tmdb_search_response.dart';
import '../../models/tmdb/tmdb_tv_detail.dart';

class TmdbRemoteDatasource {
  final TmdbApi _api;
  TmdbRemoteDatasource(this._api);

  Future<TmdbSearchResponse> searchMulti({required String query, int page = 1}) async {
    final json = await _api.searchMulti(query: query, page: page);
    return TmdbSearchResponse.fromJson(json);
  }

  Future<TmdbMovieDetail> getMovieDetails(int id) async {
    final json = await _api.getMovieDetails(id);
    return TmdbMovieDetail.fromJson(json);
  }

  Future<TmdbTvDetail> getTvDetails(int id) async {
    final json = await _api.getTvDetails(id);
    return TmdbTvDetail.fromJson(json);
  }

  Future<List<TmdbMediaResult>> getTrending() async {
    final json = await _api.getTrending();
    return (json['results'] as List<dynamic>? ?? [])
        .map((r) => TmdbMediaResult.fromJson(r as Map<String, dynamic>))
        .where((r) => r.mediaType == 'movie' || r.mediaType == 'tv')
        .toList();
  }

  Future<List<TmdbMediaResult>> getPopularMovies({int page = 1}) async {
    final json = await _api.getPopularMovies(page: page);
    return (json['results'] as List<dynamic>? ?? [])
        .map((r) {
          final map = Map<String, dynamic>.from(r as Map<String, dynamic>);
          map['media_type'] = 'movie';
          return TmdbMediaResult.fromJson(map);
        })
        .toList();
  }

  Future<List<TmdbMediaResult>> getPopularTv({int page = 1}) async {
    final json = await _api.getPopularTv(page: page);
    return (json['results'] as List<dynamic>? ?? [])
        .map((r) {
          final map = Map<String, dynamic>.from(r as Map<String, dynamic>);
          map['media_type'] = 'tv';
          return TmdbMediaResult.fromJson(map);
        })
        .toList();
  }
}
