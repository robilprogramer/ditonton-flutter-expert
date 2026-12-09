import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie/movie.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/bloc_mocks.dart';

void main() {
  late MockNowPlayingMoviesBloc nowPlaying;
  late MockPopularMoviesBloc popular;
  late MockTopRatedMoviesBloc topRated;
  late MockWatchlistMoviesBloc watchlist;
  late MockSearchMoviesBloc search;

  setUp(() {
    nowPlaying = MockNowPlayingMoviesBloc();
    popular = MockPopularMoviesBloc();
    topRated = MockTopRatedMoviesBloc();
    watchlist = MockWatchlistMoviesBloc();
    search = MockSearchMoviesBloc();
  });

  List<BlocProvider> providers() => [
    BlocProvider<NowPlayingMoviesBloc>.value(value: nowPlaying),
    BlocProvider<PopularMoviesBloc>.value(value: popular),
    BlocProvider<TopRatedMoviesBloc>.value(value: topRated),
    BlocProvider<WatchlistMoviesBloc>.value(value: watchlist),
    BlocProvider<SearchMoviesBloc>.value(value: search),
  ];

  group('HomeMoviePage', () {
    testWidgets('fetches all sections and shows their states', (tester) async {
      when(() => nowPlaying.state).thenReturn(MovieListLoaded(testMovieList));
      when(() => popular.state).thenReturn(const MovieListLoading());
      when(() => topRated.state).thenReturn(const MovieListError('Failed'));

      await tester.pumpWidget(
        testApp(page: const HomeMoviePage(), providers: providers()),
      );

      verify(() => nowPlaying.add(const FetchMovieList())).called(1);
      verify(() => popular.add(const FetchMovieList())).called(1);
      verify(() => topRated.add(const FetchMovieList())).called(1);
      expect(find.byType(MoviePosterList), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('shows a message for empty lists', (tester) async {
      when(() => nowPlaying.state).thenReturn(const MovieListLoaded([]));
      when(() => popular.state).thenReturn(const MovieListInitial());
      when(() => topRated.state).thenReturn(const MovieListInitial());

      await tester.pumpWidget(
        testApp(page: const HomeMoviePage(), providers: providers()),
      );

      expect(find.text('No movies available.'), findsOneWidget);
    });

    for (final (label, route) in [
      ('Popular', AppRoutes.popularMovies),
      ('Top Rated', AppRoutes.topRatedMovies),
    ]) {
      testWidgets('See More of $label opens $route', (tester) async {
        when(() => nowPlaying.state).thenReturn(const MovieListInitial());
        when(() => popular.state).thenReturn(const MovieListInitial());
        when(() => topRated.state).thenReturn(const MovieListInitial());
        await tester.pumpWidget(
          testApp(page: const HomeMoviePage(), providers: providers()),
        );

        final seeMore = find.text('See More');
        await tester.tap(label == 'Popular' ? seeMore.first : seeMore.last);
        await tester.pumpAndSettle();

        expectRoute(route);
      });
    }

    testWidgets('search icon opens the movie search page', (tester) async {
      when(() => nowPlaying.state).thenReturn(const MovieListInitial());
      when(() => popular.state).thenReturn(const MovieListInitial());
      when(() => topRated.state).thenReturn(const MovieListInitial());
      await tester.pumpWidget(
        testApp(page: const HomeMoviePage(), providers: providers()),
      );

      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      expectRoute(AppRoutes.searchMovies);
    });

    testWidgets('tapping a poster opens the movie detail', (tester) async {
      when(() => nowPlaying.state).thenReturn(MovieListLoaded(testMovieList));
      when(() => popular.state).thenReturn(const MovieListInitial());
      when(() => topRated.state).thenReturn(const MovieListInitial());
      await tester.pumpWidget(
        testApp(page: const HomeMoviePage(), providers: providers()),
      );

      await tester.tap(find.byType(InkWell).first);
      await tester.pumpAndSettle();

      expectRoute(AppRoutes.movieDetail);
    });

    for (final (item, route) in [
      ('Watchlist', AppRoutes.watchlistMovies),
      ('TV Series', AppRoutes.tvSeries),
      ('About', AppRoutes.about),
    ]) {
      testWidgets('drawer item $item opens $route', (tester) async {
        when(() => nowPlaying.state).thenReturn(const MovieListInitial());
        when(() => popular.state).thenReturn(const MovieListInitial());
        when(() => topRated.state).thenReturn(const MovieListInitial());
        await tester.pumpWidget(
          testApp(page: const HomeMoviePage(), providers: providers()),
        );

        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(item));
        await tester.pumpAndSettle();

        expectRoute(route);
      });
    }

    testWidgets('drawer Movies item closes the drawer', (tester) async {
      when(() => nowPlaying.state).thenReturn(const MovieListInitial());
      when(() => popular.state).thenReturn(const MovieListInitial());
      when(() => topRated.state).thenReturn(const MovieListInitial());
      await tester.pumpWidget(
        testApp(page: const HomeMoviePage(), providers: providers()),
      );

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Movies'));
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsNothing);
    });
  });

  group('PopularMoviesPage', () {
    testWidgets('shows a progress indicator while loading', (tester) async {
      when(() => popular.state).thenReturn(const MovieListLoading());

      await tester.pumpWidget(
        testApp(page: const PopularMoviesPage(), providers: providers()),
      );

      verify(() => popular.add(const FetchMovieList())).called(1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the movies when loaded', (tester) async {
      when(() => popular.state).thenReturn(MovieListLoaded(testMovieList));

      await tester.pumpWidget(
        testApp(page: const PopularMoviesPage(), providers: providers()),
      );

      expect(find.byType(MovieCard), findsOneWidget);
    });

    testWidgets('shows the error message', (tester) async {
      when(() => popular.state).thenReturn(const MovieListError('Error'));

      await tester.pumpWidget(
        testApp(page: const PopularMoviesPage(), providers: providers()),
      );

      expect(find.byKey(const Key('error_message')), findsOneWidget);
      expect(find.text('Error'), findsOneWidget);
    });
  });

  group('TopRatedMoviesPage', () {
    testWidgets('shows the movies when loaded', (tester) async {
      when(() => topRated.state).thenReturn(MovieListLoaded(testMovieList));

      await tester.pumpWidget(
        testApp(page: const TopRatedMoviesPage(), providers: providers()),
      );

      verify(() => topRated.add(const FetchMovieList())).called(1);
      expect(find.byType(MovieCard), findsOneWidget);
    });

    testWidgets('tapping a movie card opens the detail', (tester) async {
      when(() => topRated.state).thenReturn(MovieListLoaded(testMovieList));
      await tester.pumpWidget(
        testApp(page: const TopRatedMoviesPage(), providers: providers()),
      );

      await tester.tap(find.byType(MovieCard));
      await tester.pumpAndSettle();

      expectRoute(AppRoutes.movieDetail);
    });
  });

  group('WatchlistMoviesPage', () {
    testWidgets('shows an empty message', (tester) async {
      when(() => watchlist.state).thenReturn(const MovieListLoaded([]));

      await tester.pumpWidget(
        testApp(
          page: const WatchlistMoviesPage(),
          providers: providers(),
          observers: [routeObserver],
        ),
      );

      expect(find.text('Your movie watchlist is empty.'), findsOneWidget);
    });

    testWidgets('reloads the watchlist when returning to the page', (
      tester,
    ) async {
      when(
        () => watchlist.state,
      ).thenReturn(const MovieListLoaded([testWatchlistMovie]));
      await tester.pumpWidget(
        testApp(
          page: const WatchlistMoviesPage(),
          providers: providers(),
          observers: [routeObserver],
        ),
      );

      await tester.tap(find.byType(MovieCard));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(() => watchlist.add(const FetchMovieList())).called(2);
    });
  });

  group('SearchMoviesPage', () {
    testWidgets('sends the typed query to the bloc', (tester) async {
      when(() => search.state).thenReturn(const MovieListInitial());

      await tester.pumpWidget(
        testApp(page: const SearchMoviesPage(), providers: providers()),
      );
      await tester.enterText(find.byType(TextField), 'spiderman');

      verify(
        () => search.add(const SearchMoviesQueryChanged('spiderman')),
      ).called(1);
      expect(find.text('Search movies by title.'), findsOneWidget);
    });

    testWidgets('shows a progress indicator while searching', (tester) async {
      when(() => search.state).thenReturn(const MovieListLoading());

      await tester.pumpWidget(
        testApp(page: const SearchMoviesPage(), providers: providers()),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows search results', (tester) async {
      when(() => search.state).thenReturn(MovieListLoaded(testMovieList));

      await tester.pumpWidget(
        testApp(page: const SearchMoviesPage(), providers: providers()),
      );

      expect(find.byType(MovieCard), findsOneWidget);
    });

    testWidgets('shows a message when nothing is found', (tester) async {
      when(() => search.state).thenReturn(const MovieListLoaded([]));

      await tester.pumpWidget(
        testApp(page: const SearchMoviesPage(), providers: providers()),
      );

      expect(find.text('No results found.'), findsOneWidget);
    });
  });
}
