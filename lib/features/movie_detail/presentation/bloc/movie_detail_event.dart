import 'package:equatable/equatable.dart';
import '../../../../domain/entities/media_item.dart';

abstract class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();
  @override List<Object?> get props => [];
}

class MovieDetailStarted extends MovieDetailEvent {
  final MediaItem mediaItem;
  const MovieDetailStarted(this.mediaItem);
  @override List<Object?> get props => [mediaItem];
}

class MovieDetailAddToCollection extends MovieDetailEvent {
  final String collectionId;
  const MovieDetailAddToCollection(this.collectionId);
  @override List<Object?> get props => [collectionId];
}

class MovieDetailRemoveFromCollection extends MovieDetailEvent {
  final String collectionId;
  const MovieDetailRemoveFromCollection(this.collectionId);
  @override List<Object?> get props => [collectionId];
}

class MovieDetailCollectionsRefreshed extends MovieDetailEvent {
  const MovieDetailCollectionsRefreshed();
}
