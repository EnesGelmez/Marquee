import '../entities/media_item.dart';

class TmdbSearchResult {
  final List<MediaItem> items;
  final int totalResults;
  final int totalPages;
  final int currentPage;

  const TmdbSearchResult({
    required this.items,
    required this.totalResults,
    required this.totalPages,
    required this.currentPage,
  });
}

abstract class TmdbRepository {
  Future<TmdbSearchResult> searchMulti({
    required String query,
    int page = 1,
  });

  Future<MediaItem> getMovieDetails(int tmdbId);
  Future<MediaItem> getTvDetails(int tmdbId);

  Future<List<MediaItem>> getTrending({
    String mediaType = 'all',
    String timeWindow = 'week',
  });

  Future<List<MediaItem>> getPopularMovies({int page = 1});
  Future<List<MediaItem>> getPopularTv({int page = 1});
}
