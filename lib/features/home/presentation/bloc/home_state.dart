import 'package:equatable/equatable.dart';
import '../../../../domain/entities/collection.dart';
import '../../../../domain/entities/media_item.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  final HomeStatus        status;
  final List<Collection>  collections;
  final List<MediaItem>   trending;
  final String?           errorMessage;

  const HomeState({
    this.status      = HomeStatus.initial,
    this.collections = const [],
    this.trending    = const [],
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus?       status,
    List<Collection>? collections,
    List<MediaItem>?  trending,
    String?           errorMessage,
  }) =>
      HomeState(
        status:       status       ?? this.status,
        collections:  collections  ?? this.collections,
        trending:     trending     ?? this.trending,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, collections, trending, errorMessage];
}
