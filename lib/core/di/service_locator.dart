import 'package:get_it/get_it.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/local/collection_items_local_datasource.dart';
import '../../data/datasources/local/collections_local_datasource.dart';
import '../../data/datasources/local/media_items_local_datasource.dart';
import '../../data/datasources/remote/tmdb_remote_datasource.dart';
import '../../data/repositories/collections_repository_impl.dart';
import '../../data/repositories/media_repository_impl.dart';
import '../../data/repositories/tmdb_repository_impl.dart';
import '../../domain/repositories/collections_repository.dart';
import '../../domain/repositories/media_repository.dart';
import '../../domain/repositories/tmdb_repository.dart';
import '../../domain/usecases/collections/create_collection.dart';
import '../../domain/usecases/collections/delete_collection.dart';
import '../../domain/usecases/collections/get_all_collections.dart';
import '../../domain/usecases/collections/update_collection.dart';
import '../../domain/usecases/media/add_to_collection.dart';
import '../../domain/usecases/media/get_collection_items.dart';
import '../../domain/usecases/media/get_collections_for_media.dart';
import '../../domain/usecases/media/remove_from_collection.dart';
import '../../domain/usecases/media/remove_from_collection_by_media.dart';
import '../../domain/usecases/media/update_collection_item.dart';
import '../../domain/usecases/tmdb/get_content_details.dart';
import '../../domain/usecases/tmdb/get_trending.dart';
import '../../domain/usecases/tmdb/search_content.dart';
import '../database/database_helper.dart';
import '../network/tmdb_api.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  // ── Utils ────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<Uuid>(() => const Uuid());

  // ── Core ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper.instance);
  sl.registerLazySingleton<TmdbApi>(() => TmdbApi());

  // ── Data Sources ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<CollectionsLocalDatasource>(
    () => CollectionsLocalDatasource(sl()),
  );
  sl.registerLazySingleton<MediaItemsLocalDatasource>(
    () => MediaItemsLocalDatasource(sl()),
  );
  sl.registerLazySingleton<CollectionItemsLocalDatasource>(
    () => CollectionItemsLocalDatasource(
      sl(),
      onItemsChanged: () => sl<CollectionsLocalDatasource>().refresh(),
    ),
  );
  sl.registerLazySingleton<TmdbRemoteDatasource>(
    () => TmdbRemoteDatasource(sl()),
  );

  // ── Repositories ──────────────────────────────────────────────────────────
  sl.registerLazySingleton<CollectionsRepository>(
    () => CollectionsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<MediaRepository>(
    () => MediaRepositoryImpl(sl(), sl(), sl()),
  );
  sl.registerLazySingleton<TmdbRepository>(
    () => TmdbRepositoryImpl(sl()),
  );

  // ── Use Cases — Collections ───────────────────────────────────────────────
  sl.registerLazySingleton(() => GetAllCollections(sl()));
  sl.registerLazySingleton(() => CreateCollection(sl()));
  sl.registerLazySingleton(() => UpdateCollection(sl()));
  sl.registerLazySingleton(() => DeleteCollection(sl()));

  // ── Use Cases — Media ─────────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetCollectionItems(sl()));
  sl.registerLazySingleton(() => AddToCollection(sl()));
  sl.registerLazySingleton(() => RemoveFromCollection(sl()));
  sl.registerLazySingleton(() => GetCollectionsForMedia(sl()));
  sl.registerLazySingleton(() => UpdateCollectionItem(sl()));
  sl.registerLazySingleton(() => RemoveFromCollectionByMedia(sl()));

  // ── Use Cases — TMDB ──────────────────────────────────────────────────────
  sl.registerLazySingleton(() => SearchContent(sl()));
  sl.registerLazySingleton(() => GetContentDetails(sl()));
  sl.registerLazySingleton(() => GetTrending(sl()));
}
