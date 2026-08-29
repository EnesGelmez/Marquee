import '../../domain/entities/collection.dart';
import '../../domain/repositories/collections_repository.dart';
import '../datasources/local/collections_local_datasource.dart';
import '../models/collection_model.dart';

class CollectionsRepositoryImpl implements CollectionsRepository {
  final CollectionsLocalDatasource _local;
  CollectionsRepositoryImpl(this._local);

  @override
  Future<List<Collection>> getAllCollections() async {
    final models = await _local.getAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Collection?> getCollectionById(String id) async {
    final model = await _local.getById(id);
    return model?.toEntity();
  }

  @override
  Future<String> createCollection(Collection collection) =>
      _local.insert(CollectionModel.fromEntity(collection));

  @override
  Future<void> updateCollection(Collection collection) =>
      _local.update(CollectionModel.fromEntity(collection));

  @override
  Future<void> deleteCollection(String id) => _local.delete(id);

  @override
  Future<void> reorderCollections(List<String> orderedIds) =>
      _local.reorder(orderedIds);

  @override
  Stream<List<Collection>> watchAllCollections() =>
      _local.watch().map((models) => models.map((m) => m.toEntity()).toList());
}
