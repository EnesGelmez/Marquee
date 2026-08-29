import '../../entities/collection_item.dart';
import '../../repositories/media_repository.dart';

class UpdateCollectionItem {
  final MediaRepository _repository;
  UpdateCollectionItem(this._repository);

  Future<void> call(CollectionItem item) =>
      _repository.updateCollectionItem(item);
}
