import '../../entities/collection_item.dart';
import '../../repositories/media_repository.dart';

class GetCollectionItems {
  final MediaRepository _repository;
  GetCollectionItems(this._repository);

  Future<List<CollectionItem>> call(String collectionId) =>
      _repository.getCollectionItems(collectionId);

  Stream<List<CollectionItem>> watch(String collectionId) =>
      _repository.watchCollectionItems(collectionId);
}
