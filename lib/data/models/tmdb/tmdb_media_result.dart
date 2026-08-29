import '../../../domain/entities/media_item.dart';

// Shared model for multi-search results (movies + TV in one response).
class TmdbMediaResult {
  final int     id;
  final String  mediaType;   // 'movie' | 'tv'
  final String  title;
  final String? originalTitle;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final double  voteAverage;
  final int     voteCount;
  final List<int> genreIds;
  final String? originalLanguage;

  const TmdbMediaResult({
    required this.id,
    required this.mediaType,
    required this.title,
    this.originalTitle,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage    = 0.0,
    this.voteCount      = 0,
    this.genreIds       = const [],
    this.originalLanguage,
  });

  factory TmdbMediaResult.fromJson(Map<String, dynamic> json) {
    final mt = json['media_type'] as String? ?? 'movie';
    final isMovie = mt == 'movie';
    return TmdbMediaResult(
      id:               json['id'] as int,
      mediaType:        mt,
      title:            (isMovie ? json['title'] : json['name']) as String? ?? '',
      originalTitle:    (isMovie ? json['original_title'] : json['original_name']) as String?,
      overview:         json['overview'] as String?,
      posterPath:       json['poster_path'] as String?,
      backdropPath:     json['backdrop_path'] as String?,
      releaseDate:      isMovie
          ? json['release_date'] as String?
          : json['first_air_date'] as String?,
      voteAverage:      (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount:        json['vote_count'] as int? ?? 0,
      genreIds:         List<int>.from(json['genre_ids'] as List<dynamic>? ?? []),
      originalLanguage: json['original_language'] as String?,
    );
  }

  MediaItem toEntity() => MediaItem(
        id:               'tmdb_${mediaType}_$id',
        tmdbId:           id,
        mediaType:        mediaType == 'movie' ? MediaType.movie : MediaType.tv,
        title:            title,
        originalTitle:    originalTitle,
        overview:         overview,
        posterPath:       posterPath,
        backdropPath:     backdropPath,
        releaseDate:      releaseDate,
        voteAverage:      voteAverage,
        voteCount:        voteCount,
        originalLanguage: originalLanguage,
        createdAt:        DateTime.now(),
        updatedAt:        DateTime.now(),
      );
}
