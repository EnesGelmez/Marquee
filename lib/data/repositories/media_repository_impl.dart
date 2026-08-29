import 'package:uuid/uuid.dart';

import '../../domain/entities/collection_item.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/media_repository.dart';
import '../datasources/local/collection_items_local_datasource.dart';
import '../datasources/local/media_items_local_datasource.dart';
import '../models/collection_item_model.dart';
import '../models/media_item_model.dart';

class MediaRepositoryImpl implements MediaRepository {
  final MediaItemsLocalDatasource     _mediaLocal;
  final CollectionItemsLocalDatasource _collectionItemsLocal;
  final Uuid _uuid;

  MediaRepositoryImpl(this._mediaLocal, this._collectionItemsLocal, this._uuid);

  @override
  Future<List<CollectionItem>> getCollectionItems(String collectionId) async {
    final rows = await _collectionItemsLocal.getItemsWithMedia(collectionId);
    return _mapRows(rows, collectionId);
  }

  @override
  Future<void> addToCollection({
    required MediaItem mediaItem,
    required String collectionId,
  }) async {
    // Upsert the media item first so FK constraint is satisfied
    await _mediaLocal.upsert(MediaItemModel.fromEntity(mediaItem));

    final now = DateTime.now();
    final itemModel = CollectionItemModel(
      id:           _uuid.v4(),
      collectionId: collectionId,
      mediaItemId:  mediaItem.id,
      addedAtMs:    now.millisecondsSinceEpoch,
    );
    await _collectionItemsLocal.insert(itemModel);
  }

  @override
  Future<void> removeFromCollection(String collectionItemId) =>
      _collectionItemsLocal.delete(collectionItemId);

  @override
  Future<void> updateCollectionItem(CollectionItem item) =>
      _collectionItemsLocal.update(CollectionItemModel.fromEntity(item));

  @override
  Future<bool> isInCollection({
    required int tmdbId,
    required String collectionId,
  }) =>
      _collectionItemsLocal.exists(tmdbId: tmdbId, collectionId: collectionId);

  @override
  Future<List<String>> getCollectionsForMedia(int tmdbId) =>
      _collectionItemsLocal.getCollectionsForTmdbId(tmdbId);

  @override
  Future<void> removeFromCollectionByMedia({
    required int    tmdbId,
    required String mediaType,
    required String collectionId,
  }) async {
    final mediaItemId = 'tmdb_${mediaType}_$tmdbId';
    final item = await _collectionItemsLocal.getItem(
      collectionId: collectionId,
      mediaItemId:  mediaItemId,
    );
    if (item != null) await _collectionItemsLocal.delete(item.id);
  }

  @override
  Stream<List<CollectionItem>> watchCollectionItems(String collectionId) =>
      _collectionItemsLocal
          .watchItems(collectionId)
          .map((rows) => _mapRows(rows, collectionId));

  @override
  Future<MediaItem?> getMediaItemByTmdbId(int tmdbId) async {
    // Try both media types — caller should handle null case
    final movie = await _mediaLocal.getByTmdbId(tmdbId, 'movie');
    if (movie != null) return movie.toEntity();
    final tv = await _mediaLocal.getByTmdbId(tmdbId, 'tv');
    return tv?.toEntity();
  }

  List<CollectionItem> _mapRows(List<Map<String, dynamic>> rows, String collectionId) {
    return rows.map((row) {
      // Collection item columns use aliases to avoid name conflicts with media_items
      final ciMap = <String, dynamic>{
        'id':             row['ci_id'] ?? row['id'],
        'collection_id':  row['collection_id'],
        'media_item_id':  row['media_item_id'],
        'added_at':       row['ci_added_at'] ?? row['added_at'],
        'sort_order':     row['sort_order'],
        'is_watched':     row['is_watched'],
        'personal_score': row['personal_score'],
        'personal_notes': row['personal_notes'],
      };
      final miMap = <String, dynamic>{
        'id':                   row['mi_id'] ?? row['media_item_id'],
        'tmdb_id':              row['tmdb_id'],
        'media_type':           row['media_type'],
        'title':                row['title'],
        'original_title':       row['original_title'],
        'overview':             row['overview'],
        'poster_path':          row['poster_path'],
        'backdrop_path':        row['backdrop_path'],
        'release_date':         row['release_date'],
        'vote_average':         row['vote_average'],
        'vote_count':           row['vote_count'],
        'genres':               row['genres'],
        'runtime':              row['runtime'],
        'original_language':    row['original_language'],
        'production_countries': row['production_countries'],
        'cast':                 row['cast'],
        'director':             row['director'],
        'tagline':              row['tagline'],
        'status':               row['status'],
        'number_of_seasons':    row['number_of_seasons'],
        'number_of_episodes':   row['number_of_episodes'],
        'created_at':           row['created_at'],
        'updated_at':           row['updated_at'],
      };

      final ci = CollectionItemModel.fromMap(ciMap);
      final mi = MediaItemModel.fromMap(miMap).toEntity();
      return ci.toEntity(mi);
    }).toList();
  }
}
