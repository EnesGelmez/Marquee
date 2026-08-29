import '../../repositories/tmdb_repository.dart';

class SearchContent {
  final TmdbRepository _repository;
  SearchContent(this._repository);

  Future<TmdbSearchResult> call({required String query, int page = 1}) =>
      _repository.searchMulti(query: query, page: page);
}
