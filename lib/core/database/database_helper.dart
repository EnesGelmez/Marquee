import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../utils/constants.dart';

// Singleton SQLite helper. All DAOs use this to get the db instance.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path   = p.join(dbPath, AppConstants.dbName);

    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE collections (
        id           TEXT PRIMARY KEY,
        name         TEXT NOT NULL,
        description  TEXT,
        color_value  INTEGER NOT NULL,
        icon         TEXT NOT NULL DEFAULT '🎬',
        created_at   INTEGER NOT NULL,
        updated_at   INTEGER NOT NULL,
        sort_order   INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE media_items (
        id                   TEXT PRIMARY KEY,
        tmdb_id              INTEGER NOT NULL,
        media_type           TEXT NOT NULL,
        title                TEXT NOT NULL,
        original_title       TEXT,
        overview             TEXT,
        poster_path          TEXT,
        backdrop_path        TEXT,
        release_date         TEXT,
        vote_average         REAL NOT NULL DEFAULT 0.0,
        vote_count           INTEGER NOT NULL DEFAULT 0,
        genres               TEXT NOT NULL DEFAULT '[]',
        runtime              INTEGER,
        original_language    TEXT,
        production_countries TEXT NOT NULL DEFAULT '[]',
        cast                 TEXT NOT NULL DEFAULT '[]',
        director             TEXT,
        tagline              TEXT,
        status               TEXT,
        number_of_seasons    INTEGER,
        number_of_episodes   INTEGER,
        created_at           INTEGER NOT NULL,
        updated_at           INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE UNIQUE INDEX idx_media_items_tmdb
        ON media_items (tmdb_id, media_type)
    ''');

    await db.execute('''
      CREATE TABLE collection_items (
        id             TEXT PRIMARY KEY,
        collection_id  TEXT NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
        media_item_id  TEXT NOT NULL REFERENCES media_items(id) ON DELETE CASCADE,
        added_at       INTEGER NOT NULL,
        sort_order     INTEGER NOT NULL DEFAULT 0,
        is_watched     INTEGER NOT NULL DEFAULT 0,
        personal_score REAL,
        personal_notes TEXT,
        UNIQUE(collection_id, media_item_id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_collection_items_collection
        ON collection_items (collection_id)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here
  }

  Future<void> close() async => _db?.close();
}
