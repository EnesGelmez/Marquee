import '../../entities/collection.dart';
import '../../repositories/collections_repository.dart';

class UpdateCollection {
  final CollectionsRepository _repository;
  UpdateCollection(this._repository);

  Future<void> call(Collection collection) =>
      _repository.updateCollection(collection);
}
