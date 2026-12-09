import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:tv_series/src/domain/repositories/tv_series_repository.dart';

class GetTVSeasonDetails {
  GetTVSeasonDetails(this.repository);
  final TVSeriesRepository repository;

  Future<Either<Failure, TVSeason>> execute(int id, int seasonNumber) {
    return repository.getTVSeasonDetails(id, seasonNumber);
  }
}
