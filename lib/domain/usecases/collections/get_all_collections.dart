import '../../entities/collection.dart';
import '../../repositories/collections_repository.dart';

class GetAllCollections {
  final CollectionsRepository _repository;
  GetAllCollections(this._repository);

  Future<List<Collection>> call() => _repository.getAllCollections();
  Stream<List<Collection>> watch() => _repository.watchAllCollections();
}
