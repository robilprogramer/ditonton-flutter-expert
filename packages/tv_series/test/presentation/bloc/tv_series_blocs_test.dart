import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tv_series/tv_series.dart';

import '../../helpers/fake_tv_series_repository.dart';

class RecordingAnalytics extends NoopAnalyticsService {
  final events = <(String, Map<String, Object>?)>[];

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    events.add((name, parameters));
  }
}

void main() {
  late FakeTVSeriesRepository repository;
  const failure = ServerFailure('Server Failure');

  setUp(() => repository = FakeTVSeriesRepository());

  TVSeries sample() => repository.sampleSeries;

  group('TVSeriesListBloc subclasses', () {
    final builders = <String, TVSeriesListBloc Function()>{
      'airing today': () =>
          AiringTodayTVSeriesBloc(GetAiringTodayTVSeries(repository)),
      'popular': () => PopularTVSeriesBloc(GetPopularTVSeries(repository)),
      'top rated': () => TopRatedTVSeriesBloc(GetTopRatedTVSeries(repository)),
      'recommendations': () =>
          TVSeriesRecommendationsBloc(GetTVSeriesRecommendations(repository)),
    };

    for (final MapEntry(key: name, value: build) in builders.entries) {
      blocTest<TVSeriesListBloc, TVSeriesListState>(
        '$name emits [Loading, Loaded] on success',
        setUp: () => repository.listResult = Right([sample()]),
        build: build,
        act: (bloc) => bloc.add(const FetchTVSeriesList(id: 1399)),
        expect: () => [
          const TVSeriesListLoading(),
          TVSeriesListLoaded([sample()]),
        ],
      );

      blocTest<TVSeriesListBloc, TVSeriesListState>(
        '$name emits [Loading, Error] on failure',
        setUp: () => repository.listResult = const Left(failure),
        build: build,
        act: (bloc) => bloc.add(const FetchTVSeriesList(id: 1399)),
        expect: () => [
          const TVSeriesListLoading(),
          const TVSeriesListError('Server Failure'),
        ],
      );
    }

    blocTest<WatchlistTVSeriesBloc, TVSeriesListState>(
      'watchlist emits [Loading, Loaded]',
      setUp: () => repository.watchlistResult = Right([sample()]),
      build: () => WatchlistTVSeriesBloc(GetTVSeriesWatchlist(repository)),
      act: (bloc) => bloc.add(const FetchTVSeriesList()),
      expect: () => [
        const TVSeriesListLoading(),
        TVSeriesListLoaded([sample()]),
      ],
    );

    blocTest<WatchlistTVSeriesBloc, TVSeriesListState>(
      'watchlist emits [Loading, Error]',
      setUp: () =>
          repository.watchlistResult = const Left(DatabaseFailure('disk')),
      build: () => WatchlistTVSeriesBloc(GetTVSeriesWatchlist(repository)),
      act: (bloc) => bloc.add(const FetchTVSeriesList()),
      expect: () => [
        const TVSeriesListLoading(),
        const TVSeriesListError('disk'),
      ],
    );

    test('initial state is TVSeriesListInitial', () {
      expect(
        PopularTVSeriesBloc(GetPopularTVSeries(repository)).state,
        const TVSeriesListInitial(),
      );
    });
  });

  group('SearchTVSeriesBloc', () {
    SearchTVSeriesBloc build() =>
        SearchTVSeriesBloc(SearchTVSeries(repository));

    blocTest<SearchTVSeriesBloc, TVSeriesListState>(
      'emits [Loading, Loaded] after the debounce time',
      setUp: () => repository.listResult = Right([sample()]),
      build: build,
      act: (bloc) => bloc.add(const SearchTVSeriesQueryChanged(' Thrones ')),
      wait: SearchTVSeriesBloc.debounceDuration * 2,
      expect: () => [
        const TVSeriesListLoading(),
        TVSeriesListLoaded([sample()]),
      ],
      verify: (_) => expect(repository.lastSearchQuery, 'Thrones'),
    );

    blocTest<SearchTVSeriesBloc, TVSeriesListState>(
      'only searches the latest query',
      setUp: () => repository.listResult = Right([sample()]),
      build: build,
      act: (bloc) => bloc
        ..add(const SearchTVSeriesQueryChanged('Thr'))
        ..add(const SearchTVSeriesQueryChanged('Thrones')),
      wait: SearchTVSeriesBloc.debounceDuration * 2,
      expect: () => [
        const TVSeriesListLoading(),
        TVSeriesListLoaded([sample()]),
      ],
      verify: (_) => expect(repository.lastSearchQuery, 'Thrones'),
    );

    blocTest<SearchTVSeriesBloc, TVSeriesListState>(
      'emits [Loading, Error] when the search fails',
      setUp: () => repository.listResult = const Left(failure),
      build: build,
      act: (bloc) => bloc.add(const SearchTVSeriesQueryChanged('Thrones')),
      wait: SearchTVSeriesBloc.debounceDuration * 2,
      expect: () => [
        const TVSeriesListLoading(),
        const TVSeriesListError('Server Failure'),
      ],
    );

    blocTest<SearchTVSeriesBloc, TVSeriesListState>(
      'returns to the initial state for a blank query',
      build: build,
      seed: () => const TVSeriesListLoading(),
      act: (bloc) => bloc.add(const SearchTVSeriesQueryChanged('  ')),
      wait: SearchTVSeriesBloc.debounceDuration * 2,
      expect: () => [const TVSeriesListInitial()],
      verify: (_) => expect(repository.lastSearchQuery, isNull),
    );
  });

  group('TVSeriesDetailBloc', () {
    blocTest<TVSeriesDetailBloc, TVSeriesDetailState>(
      'emits [Loading, Loaded] on success',
      build: () => TVSeriesDetailBloc(GetTVSeriesDetail(repository)),
      act: (bloc) => bloc.add(const FetchTVSeriesDetail(1399)),
      expect: () => [
        const TVSeriesDetailLoading(),
        TVSeriesDetailLoaded(repository.sampleDetail),
      ],
      verify: (_) => expect(repository.lastRequestedSeriesId, 1399),
    );

    blocTest<TVSeriesDetailBloc, TVSeriesDetailState>(
      'emits [Loading, Error] on failure',
      setUp: () => repository.detailResult = const Left(failure),
      build: () => TVSeriesDetailBloc(GetTVSeriesDetail(repository)),
      act: (bloc) => bloc.add(const FetchTVSeriesDetail(1399)),
      expect: () => [
        const TVSeriesDetailLoading(),
        const TVSeriesDetailError('Server Failure'),
      ],
    );

    test('initial state is TVSeriesDetailInitial', () {
      expect(
        TVSeriesDetailBloc(GetTVSeriesDetail(repository)).state,
        const TVSeriesDetailInitial(),
      );
    });
  });

  group('TVSeasonBloc', () {
    TVSeasonBloc build() => TVSeasonBloc(GetTVSeasonDetails(repository));

    blocTest<TVSeasonBloc, TVSeasonState>(
      'loads a season and caches it',
      build: build,
      act: (bloc) async {
        bloc.add(const FetchTVSeason(seriesId: 1399, seasonNumber: 1));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const FetchTVSeason(seriesId: 1399, seasonNumber: 1));
      },
      expect: () => [
        const TVSeasonState(loadingSeasons: {1}),
        TVSeasonState(seasons: {1: repository.sampleSeason}),
      ],
      verify: (bloc) {
        expect(repository.lastRequestedSeasonNumber, 1);
        expect(bloc.state.isLoading(1), isFalse);
      },
    );

    blocTest<TVSeasonBloc, TVSeasonState>(
      'stores the error message of a failed season',
      setUp: () => repository.seasonResult = const Left(failure),
      build: build,
      act: (bloc) =>
          bloc.add(const FetchTVSeason(seriesId: 1399, seasonNumber: 2)),
      expect: () => [
        const TVSeasonState(loadingSeasons: {2}),
        const TVSeasonState(errors: {2: 'Server Failure'}),
      ],
    );

    blocTest<TVSeasonBloc, TVSeasonState>(
      'ignores a request while the season is loading',
      build: build,
      seed: () => const TVSeasonState(loadingSeasons: {1}),
      act: (bloc) =>
          bloc.add(const FetchTVSeason(seriesId: 1399, seasonNumber: 1)),
      expect: () => <TVSeasonState>[],
    );

    blocTest<TVSeasonBloc, TVSeasonState>(
      'reset clears cached seasons',
      build: build,
      seed: () => const TVSeasonState(errors: {1: 'error'}),
      act: (bloc) => bloc.add(const ResetTVSeasons()),
      expect: () => [const TVSeasonState()],
    );
  });

  group('TVSeriesWatchlistStatusBloc', () {
    late RecordingAnalytics analytics;

    setUp(() => analytics = RecordingAnalytics());

    TVSeriesWatchlistStatusBloc build() => TVSeriesWatchlistStatusBloc(
      getWatchlistStatus: GetTVSeriesWatchlistStatus(repository),
      saveWatchlist: SaveTVSeriesWatchlist(repository),
      removeWatchlist: RemoveTVSeriesWatchlist(repository),
      analytics: analytics,
    );

    blocTest<TVSeriesWatchlistStatusBloc, TVSeriesWatchlistStatusState>(
      'loads the watchlist status',
      setUp: () => repository.watchlistStatus = true,
      build: build,
      act: (bloc) => bloc.add(const LoadTVSeriesWatchlistStatus(1399)),
      expect: () => [
        const TVSeriesWatchlistStatusState(isAddedToWatchlist: true),
      ],
    );

    blocTest<TVSeriesWatchlistStatusBloc, TVSeriesWatchlistStatusState>(
      'adds a series and logs an analytics event',
      build: build,
      act: (bloc) => bloc.add(AddTVSeriesToWatchlist(repository.sampleDetail)),
      expect: () => [
        const TVSeriesWatchlistStatusState(
          isAddedToWatchlist: true,
          message: 'Added to TV Series Watchlist',
        ),
      ],
      verify: (_) {
        final (name, parameters) = analytics.events.single;
        expect(name, 'add_to_watchlist');
        expect(parameters, {'content_type': 'tv_series', 'item_id': 1399});
      },
    );

    blocTest<TVSeriesWatchlistStatusBloc, TVSeriesWatchlistStatusState>(
      'removes a series after clearing the previous message',
      setUp: () => repository.watchlistStatus = true,
      build: build,
      seed: () => const TVSeriesWatchlistStatusState(
        isAddedToWatchlist: true,
        message: 'Added to TV Series Watchlist',
      ),
      act: (bloc) =>
          bloc.add(RemoveTVSeriesFromWatchlist(repository.sampleDetail)),
      expect: () => [
        const TVSeriesWatchlistStatusState(isAddedToWatchlist: true),
        const TVSeriesWatchlistStatusState(
          message: 'Removed from TV Series Watchlist',
        ),
      ],
      verify: (_) =>
          expect(analytics.events.single.$1, 'remove_from_watchlist'),
    );

    blocTest<TVSeriesWatchlistStatusBloc, TVSeriesWatchlistStatusState>(
      'reports failures without logging analytics',
      setUp: () =>
          repository.saveResult = const Left(DatabaseFailure('disk error')),
      build: build,
      act: (bloc) => bloc.add(AddTVSeriesToWatchlist(repository.sampleDetail)),
      expect: () => [
        const TVSeriesWatchlistStatusState(
          message: 'disk error',
          isFailure: true,
        ),
      ],
      verify: (_) => expect(analytics.events, isEmpty),
    );
  });

  test('events expose their props', () {
    expect(const FetchTVSeriesList(id: 1).props, [1]);
    expect(const SearchTVSeriesQueryChanged('a').props, ['a']);
    expect(const FetchTVSeriesDetail(1).props, [1]);
    expect(const ResetTVSeasons().props, isEmpty);
    expect(const FetchTVSeason(seriesId: 1, seasonNumber: 2).props, [1, 2]);
    expect(const LoadTVSeriesWatchlistStatus(1).props, [1]);
    final detail = FakeTVSeriesRepository().sampleDetail;
    expect(AddTVSeriesToWatchlist(detail).props, [detail]);
    expect(RemoveTVSeriesFromWatchlist(detail).props, [detail]);
    expect(const TVSeriesListError('a').props, ['a']);
    expect(const TVSeriesDetailError('a').props, ['a']);
    expect(TVSeriesDetailLoaded(detail).props, [detail]);
  });
}
