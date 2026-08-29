import '../../domain/entities/collection_item.dart';
import '../../domain/entities/media_item.dart';

class CollectionItemModel {
  final String  id;
  final String  collectionId;
  final String  mediaItemId;
  final int     addedAtMs;
  final int     sortOrder;
  final int     isWatched;        // 0 or 1
  final double? personalScore;
  final String? personalNotes;

  const CollectionItemModel({
    required this.id,
    required this.collectionId,
    required this.mediaItemId,
    required this.addedAtMs,
    this.sortOrder     = 0,
    this.isWatched     = 0,
    this.personalScore,
    this.personalNotes,
  });

  factory CollectionItemModel.fromMap(Map<String, dynamic> map) => CollectionItemModel(
        id:            map['id'] as String,
        collectionId:  map['collection_id'] as String,
        mediaItemId:   map['media_item_id'] as String,
        addedAtMs:     map['added_at'] as int,
        sortOrder:     map['sort_order'] as int? ?? 0,
        isWatched:     map['is_watched'] as int? ?? 0,
        personalScore: (map['personal_score'] as num?)?.toDouble(),
        personalNotes: map['personal_notes'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id':             id,
        'collection_id':  collectionId,
        'media_item_id':  mediaItemId,
        'added_at':       addedAtMs,
        'sort_order':     sortOrder,
        'is_watched':     isWatched,
        'personal_score': personalScore,
        'personal_notes': personalNotes,
      };

  factory CollectionItemModel.fromEntity(CollectionItem entity) => CollectionItemModel(
        id:            entity.id,
        collectionId:  entity.collectionId,
        mediaItemId:   entity.mediaItemId,
        addedAtMs:     entity.addedAt.millisecondsSinceEpoch,
        sortOrder:     entity.sortOrder,
        isWatched:     entity.isWatched ? 1 : 0,
        personalScore: entity.personalScore,
        personalNotes: entity.personalNotes,
      );

  CollectionItem toEntity(MediaItem mediaItem) => CollectionItem(
        id:            id,
        collectionId:  collectionId,
        mediaItemId:   mediaItemId,
        mediaItem:     mediaItem,
        addedAt:       DateTime.fromMillisecondsSinceEpoch(addedAtMs),
        sortOrder:     sortOrder,
        isWatched:     isWatched == 1,
        personalScore: personalScore,
        personalNotes: personalNotes,
      );
}
