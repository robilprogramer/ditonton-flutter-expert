import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie/movie.dart';

class MockNowPlayingMoviesBloc extends MockBloc<MovieListEvent, MovieListState>
    implements NowPlayingMoviesBloc {}

class MockPopularMoviesBloc extends MockBloc<MovieListEvent, MovieListState>
    implements PopularMoviesBloc {}

class MockTopRatedMoviesBloc extends MockBloc<MovieListEvent, MovieListState>
    implements TopRatedMoviesBloc {}

class MockWatchlistMoviesBloc extends MockBloc<MovieListEvent, MovieListState>
    implements WatchlistMoviesBloc {}

class MockMovieRecommendationsBloc
    extends MockBloc<MovieListEvent, MovieListState>
    implements MovieRecommendationsBloc {}

class MockSearchMoviesBloc extends MockBloc<SearchMoviesEvent, MovieListState>
    implements SearchMoviesBloc {}

class MockMovieDetailBloc extends MockBloc<MovieDetailEvent, MovieDetailState>
    implements MovieDetailBloc {}

class MockMovieWatchlistStatusBloc
    extends MockBloc<MovieWatchlistStatusEvent, MovieWatchlistStatusState>
    implements MovieWatchlistStatusBloc {}

/// Wraps [page] in a [MaterialApp] whose unknown routes render their name,
/// so tests can assert navigation.
Widget testApp({
  required Widget page,
  required List<BlocProvider> providers,
  List<NavigatorObserver> observers = const [],
}) {
  return MultiBlocProvider(
    providers: providers,
    child: MaterialApp(
      home: page,
      navigatorObservers: observers,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ),
  );
}

/// Asserts that a route named [route] was pushed.
void expectRoute(String route) {
  expect(find.text('route:$route'), findsOneWidget);
}
