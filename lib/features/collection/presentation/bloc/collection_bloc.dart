import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../domain/entities/collection_item.dart';
import '../../../../domain/usecases/media/get_collection_items.dart';
import '../../../../domain/usecases/media/remove_from_collection.dart';
import '../../../../domain/usecases/media/update_collection_item.dart';
import 'collection_event.dart';
import 'collection_state.dart';

class CollectionBloc extends Bloc<CollectionEvent, CollectionState> {
  final GetCollectionItems   _getItems;
  final RemoveFromCollection _remove;
  final UpdateCollectionItem _update;

  String? _collectionId;

  CollectionBloc({
    required GetCollectionItems   getItems,
    required RemoveFromCollection remove,
    required UpdateCollectionItem update,
  })  : _getItems = getItems,
        _remove   = remove,
        _update   = update,
        super(const CollectionState()) {
    on<CollectionStarted>(_onStarted);
    on<CollectionViewToggled>(_onViewToggled);
    on<CollectionSortChanged>(_onSortChanged);
    on<CollectionItemRemoved>(_onRemoved);
    on<CollectionItemWatchedToggled>(_onWatchedToggled);
    on<CollectionItemRated>(_onRated);
  }

  static String _sortKey(String collectionId) => 'sort_pref_$collectionId';

  Future<void> _onStarted(CollectionStarted event, Emitter<CollectionState> emit) async {
    _collectionId = event.collectionId;

    // Restore saved sort preference for this collection
    final prefs     = await SharedPreferences.getInstance();
    final savedName = prefs.getString(_sortKey(event.collectionId));
    final sort = savedName != null
        ? CollectionSort.values.firstWhere(
            (s) => s.name == savedName,
            orElse: () => CollectionSort.recentlyAdded,
          )
        : CollectionSort.recentlyAdded;

    emit(state.copyWith(status: CollectionStatus.loading, sort: sort));

    await emit.forEach(
      _getItems.watch(event.collectionId),
      onData: (items) => state.copyWith(
        status: CollectionStatus.success,
        items:  items,
      ),
      onError: (e, _) => state.copyWith(
        status:       CollectionStatus.failure,
        errorMessage: e.toString(),
      ),
    );
  }

  void _onViewToggled(CollectionViewToggled _, Emitter<CollectionState> emit) {
    emit(state.copyWith(
      view: state.view == CollectionView.grid
          ? CollectionView.list
          : CollectionView.grid,
    ));
  }

  void _onSortChanged(CollectionSortChanged event, Emitter<CollectionState> emit) {
    if (_collectionId != null) {
      SharedPreferences.getInstance().then(
        (p) => p.setString(_sortKey(_collectionId!), event.sort.name),
      );
    }
    emit(state.copyWith(sort: event.sort));
  }

  Future<void> _onRemoved(
    CollectionItemRemoved event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      await _remove(event.collectionItemId);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onWatchedToggled(
    CollectionItemWatchedToggled event,
    Emitter<CollectionState> emit,
  ) async {
    // Optimistic update handled via stream re-emission
  }

  Future<void> _onRated(
    CollectionItemRated event,
    Emitter<CollectionState> emit,
  ) async {
    try {
      final i = event.item;
      final updated = CollectionItem(
        id:            i.id,
        collectionId:  i.collectionId,
        mediaItemId:   i.mediaItemId,
        mediaItem:     i.mediaItem,
        addedAt:       i.addedAt,
        sortOrder:     i.sortOrder,
        isWatched:     i.isWatched,
        personalScore: event.score, // explicit null to clear rating
        personalNotes: i.personalNotes,
      );
      await _update(updated);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }
}
