import 'package:equatable/equatable.dart';
import '../../../../domain/entities/collection_item.dart';
import 'collection_event.dart';

enum CollectionStatus  { initial, loading, success, failure }
enum CollectionView    { grid, list }

class CollectionState extends Equatable {
  final CollectionStatus   status;
  final List<CollectionItem> items;
  final CollectionView     view;
  final CollectionSort     sort;
  final String?            errorMessage;

  const CollectionState({
    this.status       = CollectionStatus.initial,
    this.items        = const [],
    this.view         = CollectionView.grid,
    this.sort         = CollectionSort.recentlyAdded,
    this.errorMessage,
  });

  List<CollectionItem> get sortedItems {
    final copy = List<CollectionItem>.from(items);
    switch (sort) {
      case CollectionSort.recentlyAdded:
        copy.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      case CollectionSort.releaseDate:
        copy.sort((a, b) =>
            (b.mediaItem.releaseDate ?? '').compareTo(a.mediaItem.releaseDate ?? ''));
      case CollectionSort.rating:
        copy.sort((a, b) =>
            b.mediaItem.voteAverage.compareTo(a.mediaItem.voteAverage));
      case CollectionSort.personalRating:
        copy.sort((a, b) =>
            (b.personalScore ?? -1).compareTo(a.personalScore ?? -1));
      case CollectionSort.alphabetical:
        copy.sort((a, b) =>
            a.mediaItem.title.compareTo(b.mediaItem.title));
    }
    return copy;
  }

  CollectionState copyWith({
    CollectionStatus?   status,
    List<CollectionItem>? items,
    CollectionView?     view,
    CollectionSort?     sort,
    String?             errorMessage,
  }) =>
      CollectionState(
        status:       status       ?? this.status,
        items:        items        ?? this.items,
        view:         view         ?? this.view,
        sort:         sort         ?? this.sort,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, items, view, sort, errorMessage];
}
