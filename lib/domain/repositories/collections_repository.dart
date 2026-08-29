import '../entities/collection.dart';

abstract class CollectionsRepository {
  Future<List<Collection>> getAllCollections();
  Future<Collection?> getCollectionById(String id);
  Future<String> createCollection(Collection collection);
  Future<void> updateCollection(Collection collection);
  Future<void> deleteCollection(String id);
  Future<void> reorderCollections(List<String> orderedIds);
  Stream<List<Collection>> watchAllCollections();
}
