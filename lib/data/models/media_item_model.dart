import 'dart:convert';
import '../../domain/entities/media_item.dart';

class MediaItemModel {
  final String   id;
  final int      tmdbId;
  final String   mediaType;   // 'movie' | 'tv'
  final String   title;
  final String?  originalTitle;
  final String?  overview;
  final String?  posterPath;
  final String?  backdropPath;
  final String?  releaseDate;
  final double   voteAverage;
  final int      voteCount;
  final String   genresJson;            // JSON array of strings
  final int?     runtime;
  final String?  originalLanguage;
  final String   countriesJson;         // JSON array of strings
  final String   castJson;              // JSON array of CastMember maps
  final String?  director;
  final String?  tagline;
  final String?  status;
  final int?     numberOfSeasons;
  final int?     numberOfEpisodes;
  final int      createdAtMs;
  final int      updatedAtMs;

  const MediaItemModel({
    required this.id,
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    this.originalTitle,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage      = 0.0,
    this.voteCount        = 0,
    this.genresJson       = '[]',
    this.runtime,
    this.originalLanguage,
    this.countriesJson    = '[]',
    this.castJson         = '[]',
    this.director,
    this.tagline,
    this.status,
    this.numberOfSeasons,
    this.numberOfEpisodes,
    required this.createdAtMs,
    required this.updatedAtMs,
  });

  factory MediaItemModel.fromMap(Map<String, dynamic> map) => MediaItemModel(
        id:                map['id'] as String,
        tmdbId:            map['tmdb_id'] as int,
        mediaType:         map['media_type'] as String,
        title:             map['title'] as String,
        originalTitle:     map['original_title'] as String?,
        overview:          map['overview'] as String?,
        posterPath:        map['poster_path'] as String?,
        backdropPath:      map['backdrop_path'] as String?,
        releaseDate:       map['release_date'] as String?,
        voteAverage:       (map['vote_average'] as num?)?.toDouble() ?? 0.0,
        voteCount:         map['vote_count'] as int? ?? 0,
        genresJson:        map['genres'] as String? ?? '[]',
        runtime:           map['runtime'] as int?,
        originalLanguage:  map['original_language'] as String?,
        countriesJson:     map['production_countries'] as String? ?? '[]',
        castJson:          map['cast'] as String? ?? '[]',
        director:          map['director'] as String?,
        tagline:           map['tagline'] as String?,
        status:            map['status'] as String?,
        numberOfSeasons:   map['number_of_seasons'] as int?,
        numberOfEpisodes:  map['number_of_episodes'] as int?,
        createdAtMs:       map['created_at'] as int,
        updatedAtMs:       map['updated_at'] as int,
      );

  Map<String, dynamic> toMap() => {
        'id':                  id,
        'tmdb_id':             tmdbId,
        'media_type':          mediaType,
        'title':               title,
        'original_title':      originalTitle,
        'overview':            overview,
        'poster_path':         posterPath,
        'backdrop_path':       backdropPath,
        'release_date':        releaseDate,
        'vote_average':        voteAverage,
        'vote_count':          voteCount,
        'genres':              genresJson,
        'runtime':             runtime,
        'original_language':   originalLanguage,
        'production_countries':countriesJson,
        'cast':                castJson,
        'director':            director,
        'tagline':             tagline,
        'status':              status,
        'number_of_seasons':   numberOfSeasons,
        'number_of_episodes':  numberOfEpisodes,
        'created_at':          createdAtMs,
        'updated_at':          updatedAtMs,
      };

  factory MediaItemModel.fromEntity(MediaItem entity) {
    final castList = entity.cast
        .map((c) => {
              'id':           c.id,
              'name':         c.name,
              'character':    c.character,
              'profile_path': c.profilePath,
              'order':        c.order,
            })
        .toList();

    return MediaItemModel(
      id:                entity.id,
      tmdbId:            entity.tmdbId,
      mediaType:         entity.mediaType == MediaType.movie ? 'movie' : 'tv',
      title:             entity.title,
      originalTitle:     entity.originalTitle,
      overview:          entity.overview,
      posterPath:        entity.posterPath,
      backdropPath:      entity.backdropPath,
      releaseDate:       entity.releaseDate,
      voteAverage:       entity.voteAverage,
      voteCount:         entity.voteCount,
      genresJson:        jsonEncode(entity.genres),
      runtime:           entity.runtime,
      originalLanguage:  entity.originalLanguage,
      countriesJson:     jsonEncode(entity.productionCountries),
      castJson:          jsonEncode(castList),
      director:          entity.director,
      tagline:           entity.tagline,
      status:            entity.status,
      numberOfSeasons:   entity.numberOfSeasons,
      numberOfEpisodes:  entity.numberOfEpisodes,
      createdAtMs:       entity.createdAt.millisecondsSinceEpoch,
      updatedAtMs:       entity.updatedAt.millisecondsSinceEpoch,
    );
  }

  MediaItem toEntity() {
    final List<dynamic> rawCast = jsonDecode(castJson) as List<dynamic>;
    final cast = rawCast.map((c) {
      final m = c as Map<String, dynamic>;
      return CastMember(
        id:          m['id'] as int,
        name:        m['name'] as String,
        character:   m['character'] as String?,
        profilePath: m['profile_path'] as String?,
        order:       m['order'] as int? ?? 0,
      );
    }).toList();

    return MediaItem(
      id:                  id,
      tmdbId:              tmdbId,
      mediaType:           mediaType == 'movie' ? MediaType.movie : MediaType.tv,
      title:               title,
      originalTitle:       originalTitle,
      overview:            overview,
      posterPath:          posterPath,
      backdropPath:        backdropPath,
      releaseDate:         releaseDate,
      voteAverage:         voteAverage,
      voteCount:           voteCount,
      genres:              List<String>.from(jsonDecode(genresJson) as List),
      runtime:             runtime,
      originalLanguage:    originalLanguage,
      productionCountries: List<String>.from(jsonDecode(countriesJson) as List),
      cast:                cast,
      director:            director,
      tagline:             tagline,
      status:              status,
      numberOfSeasons:     numberOfSeasons,
      numberOfEpisodes:    numberOfEpisodes,
      createdAt:           DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      updatedAt:           DateTime.fromMillisecondsSinceEpoch(updatedAtMs),
    );
  }
}
