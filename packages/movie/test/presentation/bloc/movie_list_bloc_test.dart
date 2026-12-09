import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:movie/movie.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  const failure = ServerFailure('Server Failure');

  group('MovieListBloc subclasses', () {
    late MockGetNowPlayingMovies getNowPlaying;
    late MockGetPopularMovies getPopular;
    late MockGetTopRatedMovies getTopRated;
    late MockGetWatchlistMovies getWatchlist;
    late MockGetMovieRecommendations getRecommendations;

    setUp(() {
      getNowPlaying = MockGetNowPlayingMovies();
      getPopular = MockGetPopularMovies();
      getTopRated = MockGetTopRatedMovies();
      getWatchlist = MockGetWatchlistMovies();
      getRecommendations = MockGetMovieRecommendations();
    });

    test('initial state is MovieListInitial', () {
      expect(
        NowPlayingMoviesBloc(getNowPlaying).state,
        const MovieListInitial(),
      );
    });

    blocTest<NowPlayingMoviesBloc, MovieListState>(
      'now playing emits [Loading, Loaded] when data is gotten successfully',
      setUp: () => when(
        getNowPlaying.execute(),
      ).thenAnswer((_) async => Right(testMovieList)),
      build: () => NowPlayingMoviesBloc(getNowPlaying),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [const MovieListLoading(), MovieListLoaded(testMovieList)],
      verify: (_) => verify(getNowPlaying.execute()),
    );

    blocTest<NowPlayingMoviesBloc, MovieListState>(
      'now playing emits [Loading, Error] when getting data fails',
      setUp: () => when(
        getNowPlaying.execute(),
      ).thenAnswer((_) async => const Left(failure)),
      build: () => NowPlayingMoviesBloc(getNowPlaying),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [
        const MovieListLoading(),
        const MovieListError('Server Failure'),
      ],
    );

    blocTest<PopularMoviesBloc, MovieListState>(
      'popular emits [Loading, Loaded]',
      setUp: () => when(
        getPopular.execute(),
      ).thenAnswer((_) async => Right(testMovieList)),
      build: () => PopularMoviesBloc(getPopular),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [const MovieListLoading(), MovieListLoaded(testMovieList)],
    );

    blocTest<PopularMoviesBloc, MovieListState>(
      'popular emits [Loading, Error]',
      setUp: () => when(
        getPopular.execute(),
      ).thenAnswer((_) async => const Left(failure)),
      build: () => PopularMoviesBloc(getPopular),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [
        const MovieListLoading(),
        const MovieListError('Server Failure'),
      ],
    );

    blocTest<TopRatedMoviesBloc, MovieListState>(
      'top rated emits [Loading, Loaded]',
      setUp: () => when(
        getTopRated.execute(),
      ).thenAnswer((_) async => Right(testMovieList)),
      build: () => TopRatedMoviesBloc(getTopRated),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [const MovieListLoading(), MovieListLoaded(testMovieList)],
    );

    blocTest<TopRatedMoviesBloc, MovieListState>(
      'top rated emits [Loading, Error]',
      setUp: () => when(
        getTopRated.execute(),
      ).thenAnswer((_) async => const Left(failure)),
      build: () => TopRatedMoviesBloc(getTopRated),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [
        const MovieListLoading(),
        const MovieListError('Server Failure'),
      ],
    );

    blocTest<WatchlistMoviesBloc, MovieListState>(
      'watchlist emits [Loading, Loaded]',
      setUp: () => when(
        getWatchlist.execute(),
      ).thenAnswer((_) async => const Right([testWatchlistMovie])),
      build: () => WatchlistMoviesBloc(getWatchlist),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [
        const MovieListLoading(),
        const MovieListLoaded([testWatchlistMovie]),
      ],
    );

    blocTest<WatchlistMoviesBloc, MovieListState>(
      'watchlist emits [Loading, Error]',
      setUp: () => when(
        getWatchlist.execute(),
      ).thenAnswer((_) async => const Left(DatabaseFailure("Can't get data"))),
      build: () => WatchlistMoviesBloc(getWatchlist),
      act: (bloc) => bloc.add(const FetchMovieList()),
      expect: () => [
        const MovieListLoading(),
        const MovieListError("Can't get data"),
      ],
    );

    blocTest<MovieRecommendationsBloc, MovieListState>(
      'recommendations emits [Loading, Loaded] for the given id',
      setUp: () => when(
        getRecommendations.execute(1),
      ).thenAnswer((_) async => Right(testMovieList)),
      build: () => MovieRecommendationsBloc(getRecommendations),
      act: (bloc) => bloc.add(const FetchMovieList(id: 1)),
      expect: () => [const MovieListLoading(), MovieListLoaded(testMovieList)],
      verify: (_) => verify(getRecommendations.execute(1)),
    );

    blocTest<MovieRecommendationsBloc, MovieListState>(
      'recommendations emits [Loading, Error]',
      setUp: () => when(
        getRecommendations.execute(1),
      ).thenAnswer((_) async => const Left(failure)),
      build: () => MovieRecommendationsBloc(getRecommendations),
      act: (bloc) => bloc.add(const FetchMovieList(id: 1)),
      expect: () => [
        const MovieListLoading(),
        const MovieListError('Server Failure'),
      ],
    );
  });

  group('SearchMoviesBloc', () {
    late MockSearchMovies searchMovies;
    const query = 'spiderman';

    setUp(() => searchMovies = MockSearchMovies());

    blocTest<SearchMoviesBloc, MovieListState>(
      'emits [Loading, Loaded] after the debounce time',
      setUp: () => when(
        searchMovies.execute(query),
      ).thenAnswer((_) async => Right(testMovieList)),
      build: () => SearchMoviesBloc(searchMovies),
      act: (bloc) => bloc.add(const SearchMoviesQueryChanged(query)),
      wait: SearchMoviesBloc.debounceDuration * 2,
      expect: () => [const MovieListLoading(), MovieListLoaded(testMovieList)],
      verify: (_) => verify(searchMovies.execute(query)),
    );

    blocTest<SearchMoviesBloc, MovieListState>(
      'only searches the latest query while the user is typing',
      setUp: () => when(
        searchMovies.execute(any),
      ).thenAnswer((_) async => Right(testMovieList)),
      build: () => SearchMoviesBloc(searchMovies),
      act: (bloc) => bloc
        ..add(const SearchMoviesQueryChanged('spi'))
        ..add(const SearchMoviesQueryChanged(query)),
      wait: SearchMoviesBloc.debounceDuration * 2,
      expect: () => [const MovieListLoading(), MovieListLoaded(testMovieList)],
      verify: (_) {
        verify(searchMovies.execute(query)).called(1);
        verifyNever(searchMovies.execute('spi'));
      },
    );

    blocTest<SearchMoviesBloc, MovieListState>(
      'emits [Loading, Error] when the search fails',
      setUp: () => when(
        searchMovies.execute(query),
      ).thenAnswer((_) async => const Left(failure)),
      build: () => SearchMoviesBloc(searchMovies),
      act: (bloc) => bloc.add(const SearchMoviesQueryChanged(query)),
      wait: SearchMoviesBloc.debounceDuration * 2,
      expect: () => [
        const MovieListLoading(),
        const MovieListError('Server Failure'),
      ],
    );

    blocTest<SearchMoviesBloc, MovieListState>(
      'returns to the initial state for a blank query without searching',
      build: () => SearchMoviesBloc(searchMovies),
      seed: () => MovieListLoaded(testMovieList),
      act: (bloc) => bloc.add(const SearchMoviesQueryChanged('   ')),
      wait: SearchMoviesBloc.debounceDuration * 2,
      expect: () => [const MovieListInitial()],
      verify: (_) => verifyZeroInteractions(searchMovies),
    );
  });

  test('events and states support value equality', () {
    expect(const FetchMovieList(id: 1), const FetchMovieList(id: 1));
    expect(
      const SearchMoviesQueryChanged('a'),
      const SearchMoviesQueryChanged('a'),
    );
    expect(const MovieListError('a').props, ['a']);
    expect(const FetchMovieList().props, [null]);
  });
}
