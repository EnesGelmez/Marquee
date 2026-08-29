import 'package:equatable/equatable.dart';
import '../../../../domain/entities/collection.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override List<Object?> get props => [];
}

class HomeStarted          extends HomeEvent { const HomeStarted(); }
class HomeCollectionsWatch extends HomeEvent { const HomeCollectionsWatch(); }

class HomeCreateCollection extends HomeEvent {
  final Collection collection;
  const HomeCreateCollection(this.collection);
  @override List<Object?> get props => [collection];
}

class HomeDeleteCollection extends HomeEvent {
  final String id;
  const HomeDeleteCollection(this.id);
  @override List<Object?> get props => [id];
}

class HomeUpdateCollection extends HomeEvent {
  final Collection collection;
  const HomeUpdateCollection(this.collection);
  @override List<Object?> get props => [collection];
}

class HomeReorderCollections extends HomeEvent {
  final List<String> orderedIds;
  const HomeReorderCollections(this.orderedIds);
  @override List<Object?> get props => [orderedIds];
}

class HomeTrendingRequested extends HomeEvent {
  const HomeTrendingRequested();
}
