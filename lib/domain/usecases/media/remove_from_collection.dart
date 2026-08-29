import '../../repositories/media_repository.dart';

class RemoveFromCollection {
  final MediaRepository _repository;
  RemoveFromCollection(this._repository);

  Future<void> call(String collectionItemId) =>
      _repository.removeFromCollection(collectionItemId);
}
