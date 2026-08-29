import 'package:equatable/equatable.dart';
import 'media_item.dart';

class CollectionItem extends Equatable {
  final String    id;
  final String    collectionId;
  final String    mediaItemId;
  final MediaItem mediaItem;
  final DateTime  addedAt;
  final int       sortOrder;
  final bool      isWatched;
  final double?   personalScore;
  final String?   personalNotes;

  const CollectionItem({
    required this.id,
    required this.collectionId,
    required this.mediaItemId,
    required this.mediaItem,
    required this.addedAt,
    this.sortOrder    = 0,
    this.isWatched    = false,
    this.personalScore,
    this.personalNotes,
  });

  CollectionItem copyWith({
    bool?   isWatched,
    double? personalScore,
    String? personalNotes,
    int?    sortOrder,
  }) =>
      CollectionItem(
        id:            id,
        collectionId:  collectionId,
        mediaItemId:   mediaItemId,
        mediaItem:     mediaItem,
        addedAt:       addedAt,
        sortOrder:     sortOrder ?? this.sortOrder,
        isWatched:     isWatched ?? this.isWatched,
        personalScore: personalScore ?? this.personalScore,
        personalNotes: personalNotes ?? this.personalNotes,
      );

  @override
  List<Object?> get props => [id, collectionId, mediaItemId, isWatched, personalScore];
}
