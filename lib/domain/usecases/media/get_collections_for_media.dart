import '../../repositories/media_repository.dart';

class GetCollectionsForMedia {
  final MediaRepository _repository;
  GetCollectionsForMedia(this._repository);

  Future<List<String>> call(int tmdbId) =>
      _repository.getCollectionsForMedia(tmdbId);
}
