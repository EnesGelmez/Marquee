import '../../entities/media_item.dart';
import '../../repositories/media_repository.dart';

class AddToCollection {
  final MediaRepository _repository;
  AddToCollection(this._repository);

  Future<void> call({
    required MediaItem mediaItem,
    required String collectionId,
  }) =>
      _repository.addToCollection(
        mediaItem: mediaItem,
        collectionId: collectionId,
      );
}
