import 'dart:async';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../../models/collection_model.dart';

class CollectionsLocalDatasource {
  final DatabaseHelper _dbHelper;
  CollectionsLocalDatasource(this._dbHelper);

  final _controller = StreamController<List<CollectionModel>>.broadcast();

  Future<Database> get _db => _dbHelper.database;

  Future<List<CollectionModel>> getAll() async {
    final db   = await _db;
    final rows = await db.rawQuery('''
      SELECT c.*, COUNT(ci.id) AS item_count,
        (SELECT GROUP_CONCAT(mi2.poster_path, '|')
         FROM (
           SELECT mi3.poster_path
           FROM collection_items ci2
           INNER JOIN media_items mi3 ON mi3.id = ci2.media_item_id
           WHERE ci2.collection_id = c.id
             AND mi3.poster_path IS NOT NULL
           ORDER BY ci2.added_at DESC
           LIMIT 4
         ) AS mi2
        ) AS preview_posters
      FROM collections c
      LEFT JOIN collection_items ci ON ci.collection_id = c.id
      GROUP BY c.id
      ORDER BY c.sort_order ASC, c.created_at DESC
    ''');
    return rows.map((r) => CollectionModel.fromMap(r)).toList();
  }

  Future<CollectionModel?> getById(String id) async {
    final db   = await _db;
    final rows = await db.query(
      'collections',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CollectionModel.fromMap(rows.first);
  }

  Future<String> insert(CollectionModel model) async {
    final db = await _db;
    await db.insert('collections', model.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    _notifyListeners();
    return model.id;
  }

  Future<void> update(CollectionModel model) async {
    final db = await _db;
    await db.update(
      'collections',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
    _notifyListeners();
  }

  Future<void> delete(String id) async {
    final db = await _db;
    await db.delete('collections', where: 'id = ?', whereArgs: [id]);
    _notifyListeners();
  }

  Future<void> reorder(List<String> orderedIds) async {
    final db    = await _db;
    final batch = db.batch();
    for (var i = 0; i < orderedIds.length; i++) {
      batch.update(
        'collections',
        {'sort_order': i, 'updated_at': DateTime.now().millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [orderedIds[i]],
      );
    }
    await batch.commit(noResult: true);
    _notifyListeners();
  }

  // Emits current data immediately on first listen, then pushes changes.
  Stream<List<CollectionModel>> watch() async* {
    yield await getAll();
    yield* _controller.stream;
  }

  Future<void> _notifyListeners() async {
    final all = await getAll();
    if (!_controller.isClosed) _controller.add(all);
  }

  Future<void> refresh() => _notifyListeners();

  void dispose() => _controller.close();
}
