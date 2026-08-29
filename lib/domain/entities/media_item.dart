import 'package:equatable/equatable.dart';

enum MediaType { movie, tv }

class MediaItem extends Equatable {
  final String    id;
  final int       tmdbId;
  final MediaType mediaType;
  final String    title;
  final String?   originalTitle;
  final String?   overview;
  final String?   posterPath;
  final String?   backdropPath;
  final String?   releaseDate;
  final double    voteAverage;
  final int       voteCount;
  final List<String> genres;
  final int?      runtime;
  final String?   originalLanguage;
  final List<String> productionCountries;
  final List<CastMember> cast;
  final String?   director;
  final String?   tagline;
  final String?   status;
  // TV specific
  final int?      numberOfSeasons;
  final int?      numberOfEpisodes;
  final DateTime  createdAt;
  final DateTime  updatedAt;

  const MediaItem({
    required this.id,
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    this.originalTitle,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage = 0.0,
    this.voteCount   = 0,
    this.genres      = const [],
    this.runtime,
    this.originalLanguage,
    this.productionCountries = const [],
    this.cast        = const [],
    this.director,
    this.tagline,
    this.status,
    this.numberOfSeasons,
    this.numberOfEpisodes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isMovie => mediaType == MediaType.movie;
  bool get isTV    => mediaType == MediaType.tv;

  String get displayYear {
    if (releaseDate == null || releaseDate!.length < 4) return '';
    return releaseDate!.substring(0, 4);
  }

  String get runtimeFormatted {
    if (runtime == null) return '';
    final h = runtime! ~/ 60;
    final m = runtime! % 60;
    if (h == 0) return '${m}m';
    return '${h}h ${m}m';
  }

  @override
  List<Object?> get props => [id, tmdbId, mediaType, title];
}

class CastMember extends Equatable {
  final int     id;
  final String  name;
  final String? character;
  final String? profilePath;
  final int     order;

  const CastMember({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
    required this.order,
  });

  @override
  List<Object?> get props => [id, name];
}
