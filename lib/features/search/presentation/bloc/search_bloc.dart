import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/constants.dart';
import '../../../../domain/usecases/tmdb/search_content.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchContent _search;
  Timer? _debounce;

  SearchBloc({required SearchContent search})
      : _search = search,
        super(const SearchState()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchLoadNextPage>(_onNextPage);
    on<SearchCleared>(_onCleared);
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    _debounce?.cancel();

    if (event.query.trim().isEmpty) {
      emit(const SearchState());
      return;
    }

    emit(state.copyWith(
      status: SearchStatus.loading,
      query:  event.query,
    ));

    final completer = Completer<void>();

    _debounce = Timer(AppConstants.searchDebounce, () async {
      try {
        final result = await _search(query: event.query.trim(), page: 1);
        if (!isClosed) {
          emit(state.copyWith(
            status:      SearchStatus.success,
            results:     result.items,
            currentPage: 1,
            totalPages:  result.totalPages,
          ));
        }
      } catch (e) {
        if (!isClosed) {
          emit(state.copyWith(
            status:       SearchStatus.failure,
            errorMessage: e.toString(),
          ));
        }
      }
      completer.complete();
    });

    await completer.future;
  }

  Future<void> _onNextPage(
    SearchLoadNextPage _,
    Emitter<SearchState> emit,
  ) async {
    if (!state.hasMore || state.status == SearchStatus.loadingMore) return;

    emit(state.copyWith(status: SearchStatus.loadingMore));
    try {
      final nextPage = state.currentPage + 1;
      final result   = await _search(query: state.query, page: nextPage);
      emit(state.copyWith(
        status:      SearchStatus.success,
        results:     [...state.results, ...result.items],
        currentPage: nextPage,
        totalPages:  result.totalPages,
      ));
    } catch (e) {
      emit(state.copyWith(
        status:       SearchStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCleared(SearchCleared _, Emitter<SearchState> emit) async {
    _debounce?.cancel();
    emit(const SearchState());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
