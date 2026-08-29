import 'dart:async';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../../models/collection_item_model.dart';

class CollectionItemsLocalDatasource {
  final DatabaseHelper _dbHelper;
  final void Function()? onItemsChanged;
  CollectionItemsLocalDatasource(this._dbHelper, {this.onItemsChanged});

  final _controllers = <String, StreamController<List<Map<String, dynamic>>>>{};

  Future<Database> get _db => _dbHelper.database;

  Future<List<Map<String, dynamic>>> getItemsWithMedia(String collectionId) async {
    final db = await _db;
    return db.rawQuery('''
      SELECT ci.*, mi.*,
             ci.id AS ci_id,
             mi.id AS mi_id,
             ci.added_at AS ci_added_at
      FROM collection_items ci
      INNER JOIN media_items mi ON mi.id = ci.media_item_id
      WHERE ci.collection_id = ?
      ORDER BY ci.sort_order ASC, ci.added_at DESC
    ''', [collectionId]);
  }

  Future<CollectionItemModel?> getItem({
    required String collectionId,
    required String mediaItemId,
  }) async {
    final db   = await _db;
    final rows = await db.query(
      'collection_items',
      where: 'collection_id = ? AND media_item_id = ?',
      whereArgs: [collectionId, mediaItemId],
      limit: 1,
    );
    return rows.isEmpty ? null : CollectionItemModel.fromMap(rows.first);
  }

  Future<bool> exists({required int tmdbId, required String collectionId}) async {
    final db   = await _db;
    final rows = await db.rawQuery('''
      SELECT ci.id FROM collection_items ci
      INNER JOIN media_items mi ON mi.id = ci.media_item_id
      WHERE mi.tmdb_id = ? AND ci.collection_id = ?
      LIMIT 1
    ''', [tmdbId, collectionId]);
    return rows.isNotEmpty;
  }

  Future<List<String>> getCollectionsForTmdbId(int tmdbId) async {
    final db   = await _db;
    final rows = await db.rawQuery('''
      SELECT ci.collection_id FROM collection_items ci
      INNER JOIN media_items mi ON mi.id = ci.media_item_id
      WHERE mi.tmdb_id = ?
    ''', [tmdbId]);
    return rows.map((r) => r['collection_id'] as String).toList();
  }

  Future<void> insert(CollectionItemModel model) async {
    final db = await _db;
    await db.insert(
      'collection_items',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await _notify(model.collectionId);
  }

  Future<void> delete(String collectionItemId) async {
    final db = await _db;
    final rows = await db.query(
      'collection_items',
      columns: ['collection_id'],
      where: 'id = ?',
      whereArgs: [collectionItemId],
      limit: 1,
    );
    await db.delete('collection_items', where: 'id = ?', whereArgs: [collectionItemId]);
    if (rows.isNotEmpty) {
      await _notify(rows.first['collection_id'] as String);
    }
  }

  Future<void> update(CollectionItemModel model) async {
    final db = await _db;
    await db.update(
      'collection_items',
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
    await _notify(model.collectionId);
  }

  Stream<List<Map<String, dynamic>>> watchItems(String collectionId) async* {
    _controllers.putIfAbsent(
      collectionId,
      () => StreamController<List<Map<String, dynamic>>>.broadcast(),
    );
    yield await getItemsWithMedia(collectionId);
    yield* _controllers[collectionId]!.stream;
  }

  Future<void> _notify(String collectionId) async {
    final ctrl = _controllers[collectionId];
    if (ctrl == null || ctrl.isClosed) return;
    final data = await getItemsWithMedia(collectionId);
    ctrl.add(data);
    onItemsChanged?.call();
  }

  void dispose(String collectionId) {
    _controllers[collectionId]?.close();
    _controllers.remove(collectionId);
  }
}
