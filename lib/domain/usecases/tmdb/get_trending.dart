import '../../entities/media_item.dart';
import '../../repositories/tmdb_repository.dart';

class GetTrending {
  final TmdbRepository _repository;
  GetTrending(this._repository);

  Future<List<MediaItem>> call() => _repository.getTrending();
}
