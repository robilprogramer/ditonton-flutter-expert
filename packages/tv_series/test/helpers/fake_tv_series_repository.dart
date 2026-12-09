import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:tv_series/src/domain/entities/tv_series.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:tv_series/src/domain/repositories/tv_series_repository.dart';

class FakeTVSeriesRepository implements TVSeriesRepository {
  final sampleSeries = const TVSeries(
    id: 1399,
    name: 'Game of Thrones',
    overview: 'Seven noble families fight for control.',
    posterPath: null,
    backdropPath: null,
    firstAirDate: '2011-04-17',
    voteAverage: 8.4,
    voteCount: 22000,
    popularity: 320.5,
    genreIds: [18, 10765],
  );

  late final sampleDetail = const TVSeriesDetail(
    id: 1399,
    name: 'Game of Thrones',
    overview: 'Seven noble families fight for control.',
    posterPath: null,
    backdropPath: null,
    firstAirDate: '2011-04-17',
    lastAirDate: '2019-05-19',
    voteAverage: 8.4,
    voteCount: 22000,
    numberOfSeasons: 1,
    numberOfEpisodes: 2,
    status: 'Ended',
    type: 'Scripted',
    originalLanguage: 'en',
    originalName: 'Game of Thrones',
    tagline: 'Winter is coming.',
    genres: [],
    seasons: [
      TVSeason(
        id: 3624,
        name: 'Season 1',
        overview: 'The first season.',
        posterPath: '/season1.jpg',
        seasonNumber: 1,
        airDate: '2011-04-17',
        episodeCount: 2,
      ),
    ],
  );

  final sampleSeason = const TVSeason(
    id: 3624,
    name: 'Season 1',
    overview: 'The first season.',
    posterPath: '/season1.jpg',
    seasonNumber: 1,
    airDate: '2011-04-17',
    episodeCount: 2,
    episodes: [
      TVEpisode(
        id: 63056,
        name: 'Winter Is Coming',
        overview: 'A long summer ends.',
        episodeNumber: 1,
        seasonNumber: 1,
        airDate: '2011-04-17',
        stillPath: '/episode1.jpg',
        voteAverage: 8.2,
      ),
    ],
  );

  Either<Failure, List<TVSeries>> listResult = const Right([]);
  Either<Failure, TVSeriesDetail>? detailResult;
  Either<Failure, TVSeason>? seasonResult;
  Either<Failure, String> saveResult = const Right(
    'Added to TV Series Watchlist',
  );
  Either<Failure, String> removeResult = const Right(
    'Removed from TV Series Watchlist',
  );
  Either<Failure, List<TVSeries>> watchlistResult = const Right([]);
  bool watchlistStatus = false;
  int? lastRequestedSeriesId;
  int? lastRequestedSeasonNumber;
  String? lastSearchQuery;

  @override
  Future<Either<Failure, List<TVSeries>>> getAiringTodayTVSeries() async =>
      listResult;

  @override
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries() async =>
      listResult;

  @override
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries() async =>
      listResult;

  @override
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id) async {
    lastRequestedSeriesId = id;
    return detailResult ?? Right(sampleDetail);
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(
    int id,
  ) async => listResult;

  @override
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query) async {
    lastSearchQuery = query;
    return listResult;
  }

  @override
  Future<Either<Failure, TVSeason>> getTVSeasonDetails(
    int id,
    int seasonNumber,
  ) async {
    lastRequestedSeriesId = id;
    lastRequestedSeasonNumber = seasonNumber;
    return seasonResult ?? Right(sampleSeason);
  }

  @override
  Future<Either<Failure, String>> saveTVWatchlist(TVSeriesDetail series) async {
    if (saveResult.fold((_) => false, (_) => true)) {
      watchlistStatus = true;
    }
    return saveResult;
  }

  @override
  Future<Either<Failure, String>> removeTVWatchlist(
    TVSeriesDetail series,
  ) async {
    if (removeResult.fold((_) => false, (_) => true)) {
      watchlistStatus = false;
    }
    return removeResult;
  }

  @override
  Future<bool> isAddedToTVWatchlist(int id) async => watchlistStatus;

  @override
  Future<Either<Failure, List<TVSeries>>> getTVWatchlist() async =>
      watchlistResult;
}
