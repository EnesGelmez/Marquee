import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/usecases/collections/create_collection.dart';
import '../../../../domain/usecases/collections/delete_collection.dart';
import '../../../../domain/usecases/collections/get_all_collections.dart';
import '../../../../domain/usecases/collections/update_collection.dart';
import '../../../../domain/usecases/tmdb/get_trending.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetAllCollections _getAll;
  final CreateCollection  _create;
  final UpdateCollection  _update;
  final DeleteCollection  _delete;
  final GetTrending       _getTrending;

  HomeBloc({
    required GetAllCollections getAll,
    required CreateCollection  create,
    required UpdateCollection  update,
    required DeleteCollection  delete,
    required GetTrending       getTrending,
  })  : _getAll      = getAll,
        _create      = create,
        _update      = update,
        _delete      = delete,
        _getTrending = getTrending,
        super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeCollectionsWatch>(_onWatch);
    on<HomeCreateCollection>(_onCreate);
    on<HomeUpdateCollection>(_onUpdate);
    on<HomeDeleteCollection>(_onDelete);
    on<HomeReorderCollections>(_onReorder);
    on<HomeTrendingRequested>(_onTrending);
  }

  Future<void> _onStarted(HomeStarted _, Emitter<HomeState> emit) async {
    emit(state.copyWith(status: HomeStatus.loading));
    add(const HomeCollectionsWatch());
    add(const HomeTrendingRequested());
  }

  Future<void> _onWatch(HomeCollectionsWatch _, Emitter<HomeState> emit) async {
    await emit.forEach(
      _getAll.watch(),
      onData: (collections) => state.copyWith(
        status:      HomeStatus.success,
        collections: collections,
      ),
      onError: (e, __) => state.copyWith(
        status:       HomeStatus.failure,
        errorMessage: e.toString(),
      ),
    );
  }

  Future<void> _onCreate(HomeCreateCollection event, Emitter<HomeState> emit) async {
    try {
      await _create(event.collection);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdate(HomeUpdateCollection event, Emitter<HomeState> emit) async {
    try {
      await _update(event.collection);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onDelete(HomeDeleteCollection event, Emitter<HomeState> emit) async {
    try {
      await _delete(event.id);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onReorder(HomeReorderCollections event, Emitter<HomeState> emit) async {
    final reordered = <dynamic>[];
    for (final id in event.orderedIds) {
      final c = state.collections.where((c) => c.id == id).firstOrNull;
      if (c != null) reordered.add(c);
    }
    emit(state.copyWith(collections: reordered.cast()));
  }

  Future<void> _onTrending(HomeTrendingRequested _, Emitter<HomeState> emit) async {
    try {
      final items = await _getTrending();
      emit(state.copyWith(trending: items));
    } catch (_) {
      // Trending is optional — silently ignore failures
    }
  }
}
