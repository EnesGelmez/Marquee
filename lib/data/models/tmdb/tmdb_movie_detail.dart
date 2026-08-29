import '../../../domain/entities/media_item.dart';

class TmdbMovieDetail {
  final int      id;
  final String   title;
  final String?  originalTitle;
  final String?  overview;
  final String?  posterPath;
  final String?  backdropPath;
  final String?  releaseDate;
  final double   voteAverage;
  final int      voteCount;
  final List<String> genres;
  final int?     runtime;
  final String?  originalLanguage;
  final List<String> productionCountries;
  final String?  tagline;
  final String?  status;
  final List<CastMember> cast;
  final String?  director;

  const TmdbMovieDetail({
    required this.id,
    required this.title,
    this.originalTitle,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage      = 0.0,
    this.voteCount        = 0,
    this.genres           = const [],
    this.runtime,
    this.originalLanguage,
    this.productionCountries = const [],
    this.tagline,
    this.status,
    this.cast             = const [],
    this.director,
  });

  factory TmdbMovieDetail.fromJson(Map<String, dynamic> json) {
    final genreList = (json['genres'] as List<dynamic>? ?? [])
        .map((g) => (g as Map<String, dynamic>)['name'] as String)
        .toList();

    final countryList = (json['production_countries'] as List<dynamic>? ?? [])
        .map((c) => (c as Map<String, dynamic>)['iso_3166_1'] as String)
        .toList();

    // Credits are appended via ?append_to_response=credits
    final credits = json['credits'] as Map<String, dynamic>?;
    final castList = <CastMember>[];
    String? directorName;

    if (credits != null) {
      final rawCast = credits['cast'] as List<dynamic>? ?? [];
      for (final c in rawCast.take(20)) {
        final cm = c as Map<String, dynamic>;
        castList.add(CastMember(
          id:          cm['id'] as int,
          name:        cm['name'] as String,
          character:   cm['character'] as String?,
          profilePath: cm['profile_path'] as String?,
          order:       cm['order'] as int? ?? 0,
        ));
      }

      final crew = credits['crew'] as List<dynamic>? ?? [];
      for (final c in crew) {
        final cm = c as Map<String, dynamic>;
        if (cm['job'] == 'Director') {
          directorName = cm['name'] as String;
          break;
        }
      }
    }

    return TmdbMovieDetail(
      id:                  json['id'] as int,
      title:               json['title'] as String? ?? '',
      originalTitle:       json['original_title'] as String?,
      overview:            json['overview'] as String?,
      posterPath:          json['poster_path'] as String?,
      backdropPath:        json['backdrop_path'] as String?,
      releaseDate:         json['release_date'] as String?,
      voteAverage:         (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount:           json['vote_count'] as int? ?? 0,
      genres:              genreList,
      runtime:             json['runtime'] as int?,
      originalLanguage:    json['original_language'] as String?,
      productionCountries: countryList,
      tagline:             json['tagline'] as String?,
      status:              json['status'] as String?,
      cast:                castList,
      director:            directorName,
    );
  }

  MediaItem toEntity() => MediaItem(
        id:                  'tmdb_movie_$id',
        tmdbId:              id,
        mediaType:           MediaType.movie,
        title:               title,
        originalTitle:       originalTitle,
        overview:            overview,
        posterPath:          posterPath,
        backdropPath:        backdropPath,
        releaseDate:         releaseDate,
        voteAverage:         voteAverage,
        voteCount:           voteCount,
        genres:              genres,
        runtime:             runtime,
        originalLanguage:    originalLanguage,
        productionCountries: productionCountries,
        cast:                cast,
        director:            director,
        tagline:             tagline,
        status:              status,
        createdAt:           DateTime.now(),
        updatedAt:           DateTime.now(),
      );
}
