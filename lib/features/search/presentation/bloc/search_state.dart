import 'package:equatable/equatable.dart';
import '../../../../domain/entities/media_item.dart';

enum SearchStatus { idle, loading, loadingMore, success, failure }

class SearchState extends Equatable {
  final SearchStatus  status;
  final String        query;
  final List<MediaItem> results;
  final int           currentPage;
  final int           totalPages;
  final String?       errorMessage;

  const SearchState({
    this.status      = SearchStatus.idle,
    this.query       = '',
    this.results     = const [],
    this.currentPage = 1,
    this.totalPages  = 1,
    this.errorMessage,
  });

  bool get hasMore => currentPage < totalPages;

  SearchState copyWith({
    SearchStatus?   status,
    String?         query,
    List<MediaItem>? results,
    int?            currentPage,
    int?            totalPages,
    String?         errorMessage,
  }) =>
      SearchState(
        status:       status       ?? this.status,
        query:        query        ?? this.query,
        results:      results      ?? this.results,
        currentPage:  currentPage  ?? this.currentPage,
        totalPages:   totalPages   ?? this.totalPages,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, query, results, currentPage, totalPages, errorMessage];
}
