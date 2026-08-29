import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/media_item.dart';
import '../../../../domain/usecases/collections/get_all_collections.dart';
import '../../../../domain/usecases/media/add_to_collection.dart';
import '../../../../domain/usecases/media/get_collections_for_media.dart';
import '../../../../domain/usecases/media/remove_from_collection_by_media.dart';
import '../../../../domain/usecases/tmdb/get_content_details.dart';
import 'movie_detail_event.dart';
import 'movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  final GetContentDetails           _getDetails;
  final GetAllCollections           _getCollections;
  final AddToCollection             _addTo;
  final RemoveFromCollectionByMedia _removeFromByMedia;
  final GetCollectionsForMedia      _getCollectionsForMedia;

  // Keep a reference to satisfy any external callers that pass RemoveFromCollection
  // (used in collection detail, not here)
  MediaItem? _currentItem;

  MovieDetailBloc({
    required GetContentDetails           getDetails,
    required GetAllCollections           getCollections,
    required AddToCollection             addTo,
    required RemoveFromCollectionByMedia removeFromByMedia,
    required GetCollectionsForMedia      getCollectionsForMedia,
  })  : _getDetails             = getDetails,
        _getCollections         = getCollections,
        _addTo                  = addTo,
        _removeFromByMedia      = removeFromByMedia,
        _getCollectionsForMedia = getCollectionsForMedia,
        super(const MovieDetailState()) {
    on<MovieDetailStarted>(_onStarted);
    on<MovieDetailAddToCollection>(_onAdd);
    on<MovieDetailRemoveFromCollection>(_onRemove);
    on<MovieDetailCollectionsRefreshed>(_onRefresh);
  }

  Future<void> _onStarted(MovieDetailStarted event, Emitter<MovieDetailState> emit) async {
    _currentItem = event.mediaItem;
    emit(state.copyWith(
      status:    MovieDetailStatus.loading,
      mediaItem: event.mediaItem,
    ));

    try {
      // Fetch rich details from TMDB
      final rich = await _getDetails(
        tmdbId:    event.mediaItem.tmdbId,
        mediaType: event.mediaItem.mediaType,
      );
      _currentItem = rich;

      // Load collections & membership in parallel
      final collections = await _getCollections();

      emit(state.copyWith(
        status:         MovieDetailStatus.success,
        mediaItem:      rich,
        allCollections: collections,
      ));

      // Refresh membership
      add(const MovieDetailCollectionsRefreshed());
    } catch (e) {
      // Fall back to the light item we already have
      emit(state.copyWith(
        status:         MovieDetailStatus.success,
        mediaItem:      event.mediaItem,
        allCollections: await _getCollections(),
      ));
      add(const MovieDetailCollectionsRefreshed());
    }
  }

  Future<void> _onRefresh(MovieDetailCollectionsRefreshed _, Emitter<MovieDetailState> emit) async {
    if (_currentItem == null) return;
    final ids = await _getCollectionsForMedia(_currentItem!.tmdbId);
    emit(state.copyWith(collectionIds: ids));
  }

  Future<void> _onAdd(
    MovieDetailAddToCollection event,
    Emitter<MovieDetailState> emit,
  ) async {
    if (_currentItem == null) return;
    try {
      await _addTo(
        mediaItem:    _currentItem!,
        collectionId: event.collectionId,
      );
      add(const MovieDetailCollectionsRefreshed());
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onRemove(
    MovieDetailRemoveFromCollection event,
    Emitter<MovieDetailState> emit,
  ) async {
    if (_currentItem == null) return;
    // Optimistic update first
    final ids = state.collectionIds
        .where((id) => id != event.collectionId)
        .toList();
    emit(state.copyWith(collectionIds: ids));
    try {
      final mediaType = _currentItem!.mediaType == MediaType.movie ? 'movie' : 'tv';
      await _removeFromByMedia(
        tmdbId:       _currentItem!.tmdbId,
        mediaType:    mediaType,
        collectionId: event.collectionId,
      );
    } catch (e) {
      // Rollback: re-add to the list
      add(const MovieDetailCollectionsRefreshed());
    }
  }
}
