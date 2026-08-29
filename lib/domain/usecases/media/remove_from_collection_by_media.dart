import '../../repositories/media_repository.dart';

class RemoveFromCollectionByMedia {
  final MediaRepository _repository;
  RemoveFromCollectionByMedia(this._repository);

  Future<void> call({
    required int    tmdbId,
    required String mediaType,
    required String collectionId,
  }) =>
      _repository.removeFromCollectionByMedia(
        tmdbId:       tmdbId,
        mediaType:    mediaType,
        collectionId: collectionId,
      );
}
