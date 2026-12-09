import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:movie/movie.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetWatchListStatus getStatus;
  late MockSaveWatchlist saveWatchlist;
  late MockRemoveWatchlist removeWatchlist;
  late MockAnalyticsService analytics;

  setUp(() {
    getStatus = MockGetWatchListStatus();
    saveWatchlist = MockSaveWatchlist();
    removeWatchlist = MockRemoveWatchlist();
    analytics = MockAnalyticsService();
    when(
      analytics.logEvent(any, parameters: anyNamed('parameters')),
    ).thenAnswer((_) async {});
  });

  MovieWatchlistStatusBloc buildBloc() => MovieWatchlistStatusBloc(
    getWatchListStatus: getStatus,
    saveWatchlist: saveWatchlist,
    removeWatchlist: removeWatchlist,
    analytics: analytics,
  );

  test('initial state is not added and has no message', () {
    expect(buildBloc().state, const MovieWatchlistStatusState());
  });

  blocTest<MovieWatchlistStatusBloc, MovieWatchlistStatusState>(
    'loads the watchlist status',
    setUp: () => when(getStatus.execute(1)).thenAnswer((_) async => true),
    build: buildBloc,
    act: (bloc) => bloc.add(const LoadMovieWatchlistStatus(1)),
    expect: () => [const MovieWatchlistStatusState(isAddedToWatchlist: true)],
  );

  blocTest<MovieWatchlistStatusBloc, MovieWatchlistStatusState>(
    'adds a movie, emits the success message and logs an analytics event',
    setUp: () {
      when(
        saveWatchlist.execute(testMovieDetail),
      ).thenAnswer((_) async => const Right('Added to Watchlist'));
      when(getStatus.execute(testMovieDetail.id)).thenAnswer((_) async => true);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const AddMovieToWatchlist(testMovieDetail)),
    expect: () => [
      const MovieWatchlistStatusState(
        isAddedToWatchlist: true,
        message: 'Added to Watchlist',
      ),
    ],
    verify: (_) => verify(
      analytics.logEvent(
        'add_to_watchlist',
        parameters: {'content_type': 'movie', 'item_id': testMovieDetail.id},
      ),
    ),
  );

  blocTest<MovieWatchlistStatusBloc, MovieWatchlistStatusState>(
    'removes a movie and clears the previous message first',
    setUp: () {
      when(
        removeWatchlist.execute(testMovieDetail),
      ).thenAnswer((_) async => const Right('Removed from Watchlist'));
      when(
        getStatus.execute(testMovieDetail.id),
      ).thenAnswer((_) async => false);
    },
    build: buildBloc,
    seed: () => const MovieWatchlistStatusState(
      isAddedToWatchlist: true,
      message: 'Added to Watchlist',
    ),
    act: (bloc) => bloc.add(const RemoveMovieFromWatchlist(testMovieDetail)),
    expect: () => [
      const MovieWatchlistStatusState(isAddedToWatchlist: true),
      const MovieWatchlistStatusState(message: 'Removed from Watchlist'),
    ],
  );

  blocTest<MovieWatchlistStatusBloc, MovieWatchlistStatusState>(
    'emits a failure message and does not log analytics when saving fails',
    setUp: () {
      when(
        saveWatchlist.execute(testMovieDetail),
      ).thenAnswer((_) async => const Left(DatabaseFailure('Failed')));
      when(
        getStatus.execute(testMovieDetail.id),
      ).thenAnswer((_) async => false);
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const AddMovieToWatchlist(testMovieDetail)),
    expect: () => [
      const MovieWatchlistStatusState(message: 'Failed', isFailure: true),
    ],
    verify: (_) => verifyNever(
      analytics.logEvent(any, parameters: anyNamed('parameters')),
    ),
  );

  test('events support value equality', () {
    expect(const LoadMovieWatchlistStatus(1).props, [1]);
    expect(const AddMovieToWatchlist(testMovieDetail).props, [testMovieDetail]);
    expect(const RemoveMovieFromWatchlist(testMovieDetail).props, [
      testMovieDetail,
    ]);
  });
}
