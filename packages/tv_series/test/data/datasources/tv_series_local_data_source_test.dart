import 'package:core/core.dart';
import 'package:tv_series/src/data/datasources/tv_series_local_data_source.dart';
import 'package:tv_series/src/data/models/tv_series_table.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_tv_series_repository.dart';

class FakeDatabaseHelper implements DatabaseHelper {
  final Map<int, Map<String, dynamic>> rows = {};
  bool fail = false;

  @override
  Future<int> insertTVWatchlist(Map<String, dynamic> series) async {
    if (fail) throw StateError('write failed');
    rows[series['id'] as int] = series;
    return 1;
  }

  @override
  Future<int> removeTVWatchlist(int id) async {
    if (fail) throw StateError('delete failed');
    return rows.remove(id) == null ? 0 : 1;
  }

  @override
  Future<Map<String, dynamic>?> getTVSeriesById(int id) async => rows[id];

  @override
  Future<List<Map<String, dynamic>>> getTVWatchlist() async =>
      rows.values.toList();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeDatabaseHelper database;
  late TVSeriesLocalDataSourceImpl source;
  late TVSeriesTable table;

  setUp(() {
    database = FakeDatabaseHelper();
    source = TVSeriesLocalDataSourceImpl(databaseHelper: database);
    table = TVSeriesTable.fromEntity(FakeTVSeriesRepository().sampleDetail);
  });

  test('inserts a TV Series watchlist item', () async {
    expect(
      await source.insertTVWatchlist(table),
      'Added to TV Series Watchlist',
    );
    expect(database.rows, contains(table.id));
  });

  test('removes a TV Series watchlist item', () async {
    await source.insertTVWatchlist(table);
    expect(
      await source.removeTVWatchlist(table),
      'Removed from TV Series Watchlist',
    );
    expect(database.rows, isEmpty);
  });

  test('returns the requested TV Series watchlist item', () async {
    await source.insertTVWatchlist(table);
    expect(await source.getTVSeriesById(table.id), table);
    expect(await source.getTVSeriesById(999), isNull);
  });

  test('returns all TV Series watchlist items', () async {
    await source.insertTVWatchlist(table);
    expect(await source.getTVWatchlist(), [table]);
  });

  test('wraps database write failures in DatabaseException', () async {
    database.fail = true;
    await expectLater(
      source.insertTVWatchlist(table),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      source.removeTVWatchlist(table),
      throwsA(isA<DatabaseException>()),
    );
  });
}
