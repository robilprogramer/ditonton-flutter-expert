import 'package:core/core.dart';
import 'package:tv_series/src/data/models/tv_series_table.dart';

abstract class TVSeriesLocalDataSource {
  Future<String> insertTVWatchlist(TVSeriesTable series);
  Future<String> removeTVWatchlist(TVSeriesTable series);
  Future<TVSeriesTable?> getTVSeriesById(int id);
  Future<List<TVSeriesTable>> getTVWatchlist();
}

class TVSeriesLocalDataSourceImpl implements TVSeriesLocalDataSource {
  TVSeriesLocalDataSourceImpl({required this.databaseHelper});

  final DatabaseHelper databaseHelper;

  @override
  Future<String> insertTVWatchlist(TVSeriesTable series) async {
    try {
      await databaseHelper.insertTVWatchlist(series.toJson());
      return 'Added to TV Series Watchlist';
    } catch (error) {
      throw DatabaseException(error.toString());
    }
  }

  @override
  Future<String> removeTVWatchlist(TVSeriesTable series) async {
    try {
      await databaseHelper.removeTVWatchlist(series.id);
      return 'Removed from TV Series Watchlist';
    } catch (error) {
      throw DatabaseException(error.toString());
    }
  }

  @override
  Future<TVSeriesTable?> getTVSeriesById(int id) async {
    final result = await databaseHelper.getTVSeriesById(id);
    return result == null ? null : TVSeriesTable.fromMap(result);
  }

  @override
  Future<List<TVSeriesTable>> getTVWatchlist() async {
    final result = await databaseHelper.getTVWatchlist();
    return result.map(TVSeriesTable.fromMap).toList();
  }
}
