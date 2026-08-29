import 'package:equatable/equatable.dart';
import '../../../../domain/entities/collection.dart';
import '../../../../domain/entities/media_item.dart';

enum MovieDetailStatus { initial, loading, success, failure }

class MovieDetailState extends Equatable {
  final MovieDetailStatus  status;
  final MediaItem?         mediaItem;
  final List<Collection>   allCollections;
  final List<String>       collectionIds; // IDs this item belongs to
  final String?            errorMessage;

  const MovieDetailState({
    this.status         = MovieDetailStatus.initial,
    this.mediaItem,
    this.allCollections = const [],
    this.collectionIds  = const [],
    this.errorMessage,
  });

  bool isInCollection(String id) => collectionIds.contains(id);

  MovieDetailState copyWith({
    MovieDetailStatus? status,
    MediaItem?         mediaItem,
    List<Collection>?  allCollections,
    List<String>?      collectionIds,
    String?            errorMessage,
  }) =>
      MovieDetailState(
        status:         status         ?? this.status,
        mediaItem:      mediaItem      ?? this.mediaItem,
        allCollections: allCollections ?? this.allCollections,
        collectionIds:  collectionIds  ?? this.collectionIds,
        errorMessage:   errorMessage   ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, mediaItem, allCollections, collectionIds, errorMessage];
}
