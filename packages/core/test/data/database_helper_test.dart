import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late DatabaseHelper helper;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async => (await helper.database).close());

  const movie = {
    'id': 1,
    'title': 'Spider-Man',
    'overview': 'Overview',
    'posterPath': '/poster.jpg',
  };
  const series = {
    'id': 1399,
    'name': 'Game of Thrones',
    'overview': 'Overview',
    'posterPath': '/poster.jpg',
    'backdropPath': null,
    'firstAirDate': '2011-04-17',
    'voteAverage': 8.4,
  };

  test('reuses the same database instance', () async {
    expect(identical(await helper.database, await helper.database), isTrue);
  });

  group('movie watchlist', () {
    test('inserts, reads, lists and removes a movie', () async {
      expect(await helper.insertMovieWatchlist(movie), 1);
      expect(await helper.getMovieById(1), movie);
      expect(await helper.getWatchlistMovies(), [movie]);

      expect(await helper.removeMovieWatchlist(1), 1);
      expect(await helper.getMovieById(1), isNull);
    });
  });

  group('TV Series watchlist', () {
    test('inserts, reads, lists and removes a series', () async {
      expect(await helper.insertTVWatchlist(series), 1399);
      expect(await helper.getTVSeriesById(1399), series);
      expect(await helper.getTVWatchlist(), [series]);

      expect(await helper.removeTVWatchlist(1399), 1);
      expect(await helper.getTVSeriesById(1399), isNull);
    });

    test('replaces an existing series with the same id', () async {
      await helper.insertTVWatchlist(series);
      await helper.insertTVWatchlist({...series, 'name': 'GoT'});

      final rows = await helper.getTVWatchlist();
      expect(rows.single['name'], 'GoT');
    });
  });

  test('upgrading from version 1 keeps movies and adds the TV table', () async {
    final dir = Directory.systemTemp.createTempSync('ditonton_db');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = p.join(dir.path, 'v1.db');
    final v1 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE watchlist (id INTEGER PRIMARY KEY, title TEXT, '
          'overview TEXT, posterPath TEXT)',
        ),
      ),
    );
    await v1.insert('watchlist', movie);
    await v1.close();

    final upgraded = DatabaseHelper(factory: databaseFactoryFfi, path: path);
    expect(await upgraded.getMovieById(1), movie);
    expect(await upgraded.getTVWatchlist(), isEmpty);
    await (await upgraded.database).close();
  });
}
