import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:tv_series/src/data/datasources/tv_series_local_data_source.dart';
import 'package:tv_series/src/data/datasources/tv_series_remote_data_source.dart';
import 'package:tv_series/src/data/models/tv_season_model.dart';
import 'package:tv_series/src/data/models/tv_series_detail_model.dart';
import 'package:tv_series/src/data/models/tv_series_model.dart';
import 'package:tv_series/src/data/models/tv_series_table.dart';
import 'package:tv_series/src/data/repositories/tv_series_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRemote implements TVSeriesRemoteDataSource {
  Object? error;
  final model = const TVSeriesModel(
    id: 1399,
    name: 'Game of Thrones',
    overview: 'Overview',
    posterPath: '/poster.jpg',
    backdropPath: '/backdrop.jpg',
    firstAirDate: '2011-04-17',
    voteAverage: 8.4,
    voteCount: 200,
    popularity: 12,
    genreIds: [18],
  );
  late final detail = const TVSeriesDetailModel(
    id: 1399,
    name: 'Game of Thrones',
    overview: 'Overview',
    posterPath: '/poster.jpg',
    backdropPath: '/backdrop.jpg',
    firstAirDate: '2011-04-17',
    lastAirDate: '2019-05-19',
    voteAverage: 8.4,
    voteCount: 200,
    numberOfSeasons: 1,
    numberOfEpisodes: 1,
    status: 'Ended',
    type: 'Scripted',
    originalLanguage: 'en',
    originalName: 'Game of Thrones',
    tagline: '',
    genres: [],
    seasons: [],
  );
  final season = const TVSeasonModel(
    id: 1,
    name: 'Season 1',
    overview: '',
    posterPath: null,
    seasonNumber: 1,
    airDate: null,
    episodeCount: 1,
  );

  void _throwIfNeeded() {
    if (error != null) throw error!;
  }

  @override
  Future<List<TVSeriesModel>> getAiringTodayTVSeries() async {
    _throwIfNeeded();
    return [model];
  }

  @override
  Future<List<TVSeriesModel>> getPopularTVSeries() async {
    _throwIfNeeded();
    return [model];
  }

  @override
  Future<List<TVSeriesModel>> getTopRatedTVSeries() async {
    _throwIfNeeded();
    return [model];
  }

  @override
  Future<TVSeriesDetailModel> getTVSeriesDetail(int id) async {
    _throwIfNeeded();
    return detail;
  }

  @override
  Future<List<TVSeriesModel>> getTVSeriesRecommendations(int id) async {
    _throwIfNeeded();
    return [model];
  }

  @override
  Future<List<TVSeriesModel>> searchTVSeries(String query) async {
    _throwIfNeeded();
    return [model];
  }

  @override
  Future<TVSeasonModel> getTVSeasonDetails(int id, int seasonNumber) async {
    _throwIfNeeded();
    return season;
  }
}

class FakeLocal implements TVSeriesLocalDataSource {
  final Map<int, TVSeriesTable> items = {};
  Object? error;

  void _throwIfNeeded() {
    if (error != null) throw error!;
  }

  @override
  Future<String> insertTVWatchlist(TVSeriesTable series) async {
    _throwIfNeeded();
    items[series.id] = series;
    return 'Added to TV Series Watchlist';
  }

  @override
  Future<String> removeTVWatchlist(TVSeriesTable series) async {
    _throwIfNeeded();
    items.remove(series.id);
    return 'Removed from TV Series Watchlist';
  }

  @override
  Future<TVSeriesTable?> getTVSeriesById(int id) async {
    _throwIfNeeded();
    return items[id];
  }

  @override
  Future<List<TVSeriesTable>> getTVWatchlist() async {
    _throwIfNeeded();
    return items.values.toList();
  }
}

void main() {
  late FakeRemote remote;
  late FakeLocal local;
  late TVSeriesRepositoryImpl repository;

  setUp(() {
    remote = FakeRemote();
    local = FakeLocal();
    repository = TVSeriesRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
    );
  });

  test(
    'maps airing today, popular, top rated and search results to entities',
    () async {
      expect(
        (await repository.getAiringTodayTVSeries())
            .getOrElse(() => [])
            .single
            .name,
        'Game of Thrones',
      );
      expect(
        (await repository.getPopularTVSeries()).getOrElse(() => []).single.id,
        1399,
      );
      expect(
        (await repository.getTopRatedTVSeries()).getOrElse(() => []).single.id,
        1399,
      );
      expect(
        (await repository.searchTVSeries(
          'Thrones',
        )).getOrElse(() => []).single.id,
        1399,
      );
      expect(
        (await repository.getTVSeriesRecommendations(
          1399,
        )).getOrElse(() => []).single.id,
        1399,
      );
    },
  );

  test('maps detail and season responses to domain entities', () async {
    final detail = await repository.getTVSeriesDetail(1399);
    final season = await repository.getTVSeasonDetails(1399, 1);

    expect(
      detail.getOrElse(() => throw StateError('missing')).name,
      'Game of Thrones',
    );
    expect(season.getOrElse(() => throw StateError('missing')).seasonNumber, 1);
  });

  test('converts server errors to ServerFailure', () async {
    remote.error = ServerException();
    final result = await repository.getPopularTVSeries();
    expect(result.fold((_) => true, (_) => false), isTrue);
  });

  test('converts network errors to ConnectionFailure', () async {
    remote.error = const SocketException('offline');
    final result = await repository.getPopularTVSeries();
    expect(
      result.fold((failure) => failure, (_) => null),
      const ConnectionFailure('Failed to connect to the network.'),
    );
  });

  test('saves, removes, checks, and lists the local TV watchlist', () async {
    final detail = (await repository.getTVSeriesDetail(
      1399,
    )).getOrElse(() => throw StateError('missing'));

    expect(
      await repository.saveTVWatchlist(detail),
      const Right('Added to TV Series Watchlist'),
    );
    expect(await repository.isAddedToTVWatchlist(1399), isTrue);
    expect(
      (await repository.getTVWatchlist()).getOrElse(() => []).single.id,
      1399,
    );
    expect(
      await repository.removeTVWatchlist(detail),
      const Right('Removed from TV Series Watchlist'),
    );
    expect(await repository.isAddedToTVWatchlist(1399), isFalse);
  });

  test('returns an empty local watchlist when no items are stored', () async {
    expect((await repository.getTVWatchlist()).getOrElse(() => []), isEmpty);
  });

  test('converts detail and season request failures', () async {
    remote.error = ServerException();
    final detail = await repository.getTVSeriesDetail(1399);
    expect(
      detail.fold((failure) => failure, (_) => null),
      const ServerFailure('Unable to load TV Series detail.'),
    );

    remote.error = const SocketException('offline');
    final season = await repository.getTVSeasonDetails(1399, 1);
    expect(
      season.fold((failure) => failure, (_) => null),
      const ConnectionFailure('Failed to connect to the network.'),
    );
  });

  test('converts local database errors to DatabaseFailure', () async {
    final detail = (await repository.getTVSeriesDetail(
      1399,
    )).getOrElse(() => throw StateError('missing'));
    local.error = DatabaseException('disk error');

    final save = await repository.saveTVWatchlist(detail);
    final remove = await repository.removeTVWatchlist(detail);
    final watchlist = await repository.getTVWatchlist();

    expect(
      save.fold((failure) => failure, (_) => null),
      const DatabaseFailure('disk error'),
    );
    expect(
      remove.fold((failure) => failure, (_) => null),
      const DatabaseFailure('disk error'),
    );
    expect(
      watchlist.fold((failure) => failure, (_) => null),
      const DatabaseFailure('disk error'),
    );
    expect(await repository.isAddedToTVWatchlist(1399), isFalse);
  });

  test('converts TLS handshake errors (SSL pinning) to SSLFailure', () async {
    remote.error = const HandshakeException('CERTIFICATE_VERIFY_FAILED');

    final list = await repository.getPopularTVSeries();
    final detail = await repository.getTVSeriesDetail(1399);

    const failure = SSLFailure(TVSeriesRepositoryImpl.sslFailureMessage);
    expect(list.fold((failure) => failure, (_) => null), failure);
    expect(detail.fold((failure) => failure, (_) => null), failure);
  });

  test('converts unexpected errors to ServerFailure', () async {
    remote.error = StateError('boom');

    final result = await repository.getTopRatedTVSeries();

    expect(result.isLeft(), isTrue);
  });

  test('converts unexpected local errors to DatabaseFailure', () async {
    final detail = (await repository.getTVSeriesDetail(
      1399,
    )).getOrElse(() => throw StateError('missing'));
    local.error = StateError('unexpected');

    expect((await repository.saveTVWatchlist(detail)).isLeft(), isTrue);
    expect((await repository.removeTVWatchlist(detail)).isLeft(), isTrue);
    expect((await repository.getTVWatchlist()).isLeft(), isTrue);
  });
}
