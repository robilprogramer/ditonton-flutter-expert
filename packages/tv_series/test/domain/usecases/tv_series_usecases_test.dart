import 'package:dartz/dartz.dart';
import 'package:tv_series/src/domain/usecases/get_airing_today_tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_popular_tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_top_rated_tv_series.dart';
import 'package:tv_series/src/domain/usecases/get_tv_season_details.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_detail.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_recommendations.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_watchlist.dart';
import 'package:tv_series/src/domain/usecases/get_tv_series_watchlist_status.dart';
import 'package:tv_series/src/domain/usecases/remove_tv_series_watchlist.dart';
import 'package:tv_series/src/domain/usecases/save_tv_series_watchlist.dart';
import 'package:tv_series/src/domain/usecases/search_tv_series.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_tv_series_repository.dart';

void main() {
  late FakeTVSeriesRepository repository;

  setUp(() {
    repository = FakeTVSeriesRepository()
      ..listResult = Right([FakeTVSeriesRepository().sampleSeries])
      ..watchlistResult = Right([FakeTVSeriesRepository().sampleSeries]);
  });

  test('fetches airing today TV Series', () async {
    final result = await GetAiringTodayTVSeries(repository).execute();
    expect(result.getOrElse(() => []).single.id, 1399);
  });

  test('fetches popular TV Series', () async {
    final result = await GetPopularTVSeries(repository).execute();
    expect(result.getOrElse(() => []).single.id, 1399);
  });

  test('fetches top rated TV Series', () async {
    final result = await GetTopRatedTVSeries(repository).execute();
    expect(result.getOrElse(() => []).single.id, 1399);
  });

  test('fetches TV Series detail', () async {
    final result = await GetTVSeriesDetail(repository).execute(1399);
    expect(result.getOrElse(() => throw StateError('missing')).id, 1399);
    expect(repository.lastRequestedSeriesId, 1399);
  });

  test('fetches TV Series recommendations', () async {
    final result = await GetTVSeriesRecommendations(repository).execute(1399);
    expect(result.getOrElse(() => []).single.id, 1399);
  });

  test('searches TV Series using the submitted query', () async {
    await SearchTVSeries(repository).execute('  Thrones  ');
    expect(repository.lastSearchQuery, '  Thrones  ');
  });

  test('fetches a season and its episodes', () async {
    final result = await GetTVSeasonDetails(repository).execute(1399, 1);
    expect(result.getOrElse(() => throw StateError('missing')).seasonNumber, 1);
    expect(repository.lastRequestedSeasonNumber, 1);
  });

  test('saves TV Series to watchlist', () async {
    final result = await SaveTVSeriesWatchlist(
      repository,
    ).execute(repository.sampleDetail);
    expect(result, const Right('Added to TV Series Watchlist'));
  });

  test('removes TV Series from watchlist', () async {
    final result = await RemoveTVSeriesWatchlist(
      repository,
    ).execute(repository.sampleDetail);
    expect(result, const Right('Removed from TV Series Watchlist'));
  });

  test('checks TV Series watchlist status', () async {
    repository.watchlistStatus = true;
    expect(await GetTVSeriesWatchlistStatus(repository).execute(1399), isTrue);
  });

  test('loads TV Series watchlist', () async {
    final result = await GetTVSeriesWatchlist(repository).execute();
    expect(result.getOrElse(() => []).single.id, 1399);
  });
}
