import '../../domain/entities/media_item.dart';
import '../../domain/repositories/tmdb_repository.dart';
import '../datasources/remote/tmdb_remote_datasource.dart';

class TmdbRepositoryImpl implements TmdbRepository {
  final TmdbRemoteDatasource _remote;
  TmdbRepositoryImpl(this._remote);

  @override
  Future<TmdbSearchResult> searchMulti({required String query, int page = 1}) async {
    final response = await _remote.searchMulti(query: query, page: page);
    return TmdbSearchResult(
      items:        response.toEntities(),
      totalResults: response.totalResults,
      totalPages:   response.totalPages,
      currentPage:  response.page,
    );
  }

  @override
  Future<MediaItem> getMovieDetails(int tmdbId) async {
    final detail = await _remote.getMovieDetails(tmdbId);
    return detail.toEntity();
  }

  @override
  Future<MediaItem> getTvDetails(int tmdbId) async {
    final detail = await _remote.getTvDetails(tmdbId);
    return detail.toEntity();
  }

  @override
  Future<List<MediaItem>> getTrending({
    String mediaType  = 'all',
    String timeWindow = 'week',
  }) async {
    final results = await _remote.getTrending();
    return results.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<MediaItem>> getPopularMovies({int page = 1}) async {
    final results = await _remote.getPopularMovies(page: page);
    return results.map((r) => r.toEntity()).toList();
  }

  @override
  Future<List<MediaItem>> getPopularTv({int page = 1}) async {
    final results = await _remote.getPopularTv(page: page);
    return results.map((r) => r.toEntity()).toList();
  }
}
