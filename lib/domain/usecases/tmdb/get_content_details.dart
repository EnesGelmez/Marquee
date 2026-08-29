import '../../entities/media_item.dart';
import '../../repositories/tmdb_repository.dart';

class GetContentDetails {
  final TmdbRepository _repository;
  GetContentDetails(this._repository);

  Future<MediaItem> call({required int tmdbId, required MediaType mediaType}) {
    return mediaType == MediaType.movie
        ? _repository.getMovieDetails(tmdbId)
        : _repository.getTvDetails(tmdbId);
  }
}
