import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:tv_series/src/domain/repositories/tv_series_repository.dart';

class RemoveTVSeriesWatchlist {
  RemoveTVSeriesWatchlist(this.repository);
  final TVSeriesRepository repository;

  Future<Either<Failure, String>> execute(TVSeriesDetail series) {
    return repository.removeTVWatchlist(series);
  }
}
