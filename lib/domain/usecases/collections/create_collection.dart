import '../../entities/collection.dart';
import '../../repositories/collections_repository.dart';

class CreateCollection {
  final CollectionsRepository _repository;
  CreateCollection(this._repository);

  Future<String> call(Collection collection) =>
      _repository.createCollection(collection);
}
