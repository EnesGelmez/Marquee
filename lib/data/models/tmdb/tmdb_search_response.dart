import '../../../domain/entities/media_item.dart';
import 'tmdb_media_result.dart';

class TmdbSearchResponse {
  final int page;
  final List<TmdbMediaResult> results;
  final int totalResults;
  final int totalPages;

  const TmdbSearchResponse({
    required this.page,
    required this.results,
    required this.totalResults,
    required this.totalPages,
  });

  factory TmdbSearchResponse.fromJson(Map<String, dynamic> json) =>
      TmdbSearchResponse(
        page:         json['page'] as int? ?? 1,
        results:      (json['results'] as List<dynamic>? ?? [])
            .map((r) => TmdbMediaResult.fromJson(r as Map<String, dynamic>))
            .where((r) => r.mediaType == 'movie' || r.mediaType == 'tv')
            .toList(),
        totalResults: json['total_results'] as int? ?? 0,
        totalPages:   json['total_pages'] as int? ?? 1,
      );

  List<MediaItem> toEntities() =>
      results.map((r) => r.toEntity()).toList();
}
