import '../../repositories/collections_repository.dart';

class DeleteCollection {
  final CollectionsRepository _repository;
  DeleteCollection(this._repository);

  Future<void> call(String id) => _repository.deleteCollection(id);
}
