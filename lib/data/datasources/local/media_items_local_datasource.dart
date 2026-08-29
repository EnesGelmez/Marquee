import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../../models/media_item_model.dart';

class MediaItemsLocalDatasource {
  final DatabaseHelper _dbHelper;
  MediaItemsLocalDatasource(this._dbHelper);

  Future<Database> get _db => _dbHelper.database;

  Future<MediaItemModel?> getById(String id) async {
    final db   = await _db;
    final rows = await db.query('media_items', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : MediaItemModel.fromMap(rows.first);
  }

  Future<MediaItemModel?> getByTmdbId(int tmdbId, String mediaType) async {
    final db   = await _db;
    final rows = await db.query(
      'media_items',
      where: 'tmdb_id = ? AND media_type = ?',
      whereArgs: [tmdbId, mediaType],
      limit: 1,
    );
    return rows.isEmpty ? null : MediaItemModel.fromMap(rows.first);
  }

  Future<String> upsert(MediaItemModel model) async {
    final db = await _db;
    await db.insert(
      'media_items',
      model.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return model.id;
  }
}
