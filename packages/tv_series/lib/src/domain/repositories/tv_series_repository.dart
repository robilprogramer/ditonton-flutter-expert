import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:tv_series/src/domain/entities/tv_series.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';

abstract class TVSeriesRepository {
  Future<Either<Failure, List<TVSeries>>> getAiringTodayTVSeries();
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries();
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries();
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id);
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(int id);
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query);
  Future<Either<Failure, TVSeason>> getTVSeasonDetails(
    int id,
    int seasonNumber,
  );
  Future<Either<Failure, String>> saveTVWatchlist(TVSeriesDetail series);
  Future<Either<Failure, String>> removeTVWatchlist(TVSeriesDetail series);
  Future<bool> isAddedToTVWatchlist(int id);
  Future<Either<Failure, List<TVSeries>>> getTVWatchlist();
}
