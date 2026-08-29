import '../entities/collection_item.dart';
import '../entities/media_item.dart';

abstract class MediaRepository {
  Future<List<CollectionItem>> getCollectionItems(String collectionId);
  Future<void> addToCollection({
    required MediaItem mediaItem,
    required String collectionId,
  });
  Future<void> removeFromCollection(String collectionItemId);
  Future<void> updateCollectionItem(CollectionItem item);
  Future<bool> isInCollection({required int tmdbId, required String collectionId});
  Future<List<String>> getCollectionsForMedia(int tmdbId);
  Future<void> removeFromCollectionByMedia({required int tmdbId, required String mediaType, required String collectionId});
  Stream<List<CollectionItem>> watchCollectionItems(String collectionId);
  Future<MediaItem?> getMediaItemByTmdbId(int tmdbId);
}
