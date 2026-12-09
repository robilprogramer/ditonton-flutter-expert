import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Owns the local SQLite database that stores the movie and TV Series
/// watchlists. Feature modules talk to it through plain maps so that the core
/// module does not depend on feature models.
class DatabaseHelper {
  DatabaseHelper({DatabaseFactory? factory, String? path})
    : _factory = factory,
      _path = path;

  static const databaseName = 'ditonton.db';
  static const databaseVersion = 2;
  static const movieWatchlistTable = 'watchlist';
  static const tvWatchlistTable = 'tv_watchlist';

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path =
        _path ?? p.join(await factory.getDatabasesPath(), databaseName);
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createMovieWatchlistTable(db);
    await _createTVWatchlistTable(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createTVWatchlistTable(db);
    }
  }

  Future<void> _createMovieWatchlistTable(Database db) {
    return db.execute('''
      CREATE TABLE IF NOT EXISTS $movieWatchlistTable (
        id INTEGER PRIMARY KEY,
        title TEXT,
        overview TEXT,
        posterPath TEXT
      );
    ''');
  }

  Future<void> _createTVWatchlistTable(Database db) {
    return db.execute('''
      CREATE TABLE IF NOT EXISTS $tvWatchlistTable (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        overview TEXT NOT NULL,
        posterPath TEXT,
        backdropPath TEXT,
        firstAirDate TEXT,
        voteAverage REAL NOT NULL DEFAULT 0
      );
    ''');
  }

  Future<int> insertMovieWatchlist(Map<String, dynamic> movie) async {
    final db = await database;
    return db.insert(
      movieWatchlistTable,
      movie,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> removeMovieWatchlist(int id) async {
    final db = await database;
    return db.delete(movieWatchlistTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getMovieById(int id) async {
    final db = await database;
    final results = await db.query(
      movieWatchlistTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isEmpty ? null : results.first;
  }

  Future<List<Map<String, dynamic>>> getWatchlistMovies() async {
    final db = await database;
    return db.query(movieWatchlistTable);
  }

  Future<int> insertTVWatchlist(Map<String, dynamic> series) async {
    final db = await database;
    return db.insert(
      tvWatchlistTable,
      series,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> removeTVWatchlist(int id) async {
    final db = await database;
    return db.delete(tvWatchlistTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getTVSeriesById(int id) async {
    final db = await database;
    final results = await db.query(
      tvWatchlistTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isEmpty ? null : results.first;
  }

  Future<List<Map<String, dynamic>>> getTVWatchlist() async {
    final db = await database;
    return db.query(tvWatchlistTable, orderBy: 'name COLLATE NOCASE ASC');
  }
}
