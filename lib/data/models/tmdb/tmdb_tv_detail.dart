import '../../../domain/entities/media_item.dart';

class TmdbTvDetail {
  final int      id;
  final String   name;
  final String?  originalName;
  final String?  overview;
  final String?  posterPath;
  final String?  backdropPath;
  final String?  firstAirDate;
  final double   voteAverage;
  final int      voteCount;
  final List<String> genres;
  final int?     episodeRunTime;
  final String?  originalLanguage;
  final List<String> originCountry;
  final String?  tagline;
  final String?  status;
  final int      numberOfSeasons;
  final int      numberOfEpisodes;
  final List<CastMember> cast;
  final String?  creator;

  const TmdbTvDetail({
    required this.id,
    required this.name,
    this.originalName,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.firstAirDate,
    this.voteAverage      = 0.0,
    this.voteCount        = 0,
    this.genres           = const [],
    this.episodeRunTime,
    this.originalLanguage,
    this.originCountry    = const [],
    this.tagline,
    this.status,
    this.numberOfSeasons  = 0,
    this.numberOfEpisodes = 0,
    this.cast             = const [],
    this.creator,
  });

  factory TmdbTvDetail.fromJson(Map<String, dynamic> json) {
    final genreList = (json['genres'] as List<dynamic>? ?? [])
        .map((g) => (g as Map<String, dynamic>)['name'] as String)
        .toList();

    final runtimes = json['episode_run_time'] as List<dynamic>? ?? [];
    final runtime = runtimes.isNotEmpty ? runtimes.first as int? : null;

    final countries = List<String>.from(json['origin_country'] as List<dynamic>? ?? []);

    final credits = json['credits'] as Map<String, dynamic>?;
    final castList = <CastMember>[];
    String? creatorName;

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
    }

    final creators = json['created_by'] as List<dynamic>? ?? [];
    if (creators.isNotEmpty) {
      creatorName = (creators.first as Map<String, dynamic>)['name'] as String?;
    }

    return TmdbTvDetail(
      id:               json['id'] as int,
      name:             json['name'] as String? ?? '',
      originalName:     json['original_name'] as String?,
      overview:         json['overview'] as String?,
      posterPath:       json['poster_path'] as String?,
      backdropPath:     json['backdrop_path'] as String?,
      firstAirDate:     json['first_air_date'] as String?,
      voteAverage:      (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      voteCount:        json['vote_count'] as int? ?? 0,
      genres:           genreList,
      episodeRunTime:   runtime,
      originalLanguage: json['original_language'] as String?,
      originCountry:    countries,
      tagline:          json['tagline'] as String?,
      status:           json['status'] as String?,
      numberOfSeasons:  json['number_of_seasons'] as int? ?? 0,
      numberOfEpisodes: json['number_of_episodes'] as int? ?? 0,
      cast:             castList,
      creator:          creatorName,
    );
  }

  MediaItem toEntity() => MediaItem(
        id:                  'tmdb_tv_$id',
        tmdbId:              id,
        mediaType:           MediaType.tv,
        title:               name,
        originalTitle:       originalName,
        overview:            overview,
        posterPath:          posterPath,
        backdropPath:        backdropPath,
        releaseDate:         firstAirDate,
        voteAverage:         voteAverage,
        voteCount:           voteCount,
        genres:              genres,
        runtime:             episodeRunTime,
        originalLanguage:    originalLanguage,
        productionCountries: originCountry,
        cast:                cast,
        director:            creator,
        tagline:             tagline,
        status:              status,
        numberOfSeasons:     numberOfSeasons,
        numberOfEpisodes:    numberOfEpisodes,
        createdAt:           DateTime.now(),
        updatedAt:           DateTime.now(),
      );
}
