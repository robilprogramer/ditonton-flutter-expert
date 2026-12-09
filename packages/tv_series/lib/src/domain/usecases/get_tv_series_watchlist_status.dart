import 'package:tv_series/src/domain/repositories/tv_series_repository.dart';

class GetTVSeriesWatchlistStatus {
  GetTVSeriesWatchlistStatus(this.repository);
  final TVSeriesRepository repository;

  Future<bool> execute(int id) => repository.isAddedToTVWatchlist(id);
}
