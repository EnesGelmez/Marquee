import 'package:equatable/equatable.dart';
import '../../../../domain/entities/collection_item.dart';

abstract class CollectionEvent extends Equatable {
  const CollectionEvent();
  @override List<Object?> get props => [];
}

class CollectionStarted extends CollectionEvent {
  final String collectionId;
  const CollectionStarted(this.collectionId);
  @override List<Object?> get props => [collectionId];
}

class CollectionViewToggled extends CollectionEvent {
  const CollectionViewToggled();
}

class CollectionSortChanged extends CollectionEvent {
  final CollectionSort sort;
  const CollectionSortChanged(this.sort);
  @override List<Object?> get props => [sort];
}

class CollectionItemRemoved extends CollectionEvent {
  final String collectionItemId;
  const CollectionItemRemoved(this.collectionItemId);
  @override List<Object?> get props => [collectionItemId];
}

class CollectionItemWatchedToggled extends CollectionEvent {
  final CollectionItem item;
  const CollectionItemWatchedToggled(this.item);
  @override List<Object?> get props => [item];
}

class CollectionItemRated extends CollectionEvent {
  final CollectionItem item;
  final double?        score; // null = remove rating
  const CollectionItemRated(this.item, this.score);
  @override List<Object?> get props => [item, score];
}

enum CollectionSort { recentlyAdded, releaseDate, rating, personalRating, alphabetical }
