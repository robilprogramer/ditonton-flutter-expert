import 'package:core/core.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:ditonton/about_page.dart';
import 'package:ditonton/injection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie/movie.dart';
import 'package:tv_series/tv_series.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final analytics = locator<AnalyticsService>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => locator<NowPlayingMoviesBloc>()),
        BlocProvider(create: (_) => locator<PopularMoviesBloc>()),
        BlocProvider(create: (_) => locator<TopRatedMoviesBloc>()),
        BlocProvider(create: (_) => locator<WatchlistMoviesBloc>()),
        BlocProvider(create: (_) => locator<MovieRecommendationsBloc>()),
        BlocProvider(create: (_) => locator<SearchMoviesBloc>()),
        BlocProvider(create: (_) => locator<MovieDetailBloc>()),
        BlocProvider(create: (_) => locator<MovieWatchlistStatusBloc>()),
        BlocProvider(create: (_) => locator<AiringTodayTVSeriesBloc>()),
        BlocProvider(create: (_) => locator<PopularTVSeriesBloc>()),
        BlocProvider(create: (_) => locator<TopRatedTVSeriesBloc>()),
        BlocProvider(create: (_) => locator<WatchlistTVSeriesBloc>()),
        BlocProvider(create: (_) => locator<TVSeriesRecommendationsBloc>()),
        BlocProvider(create: (_) => locator<SearchTVSeriesBloc>()),
        BlocProvider(create: (_) => locator<TVSeriesDetailBloc>()),
        BlocProvider(create: (_) => locator<TVSeasonBloc>()),
        BlocProvider(create: (_) => locator<TVSeriesWatchlistStatusBloc>()),
      ],
      child: MaterialApp(
        title: 'Ditonton',
        theme: appTheme,
        home: const HomeMoviePage(),
        navigatorObservers: [routeObserver, ...analytics.navigatorObservers],
        onGenerateRoute: (settings) => onGenerateRoute(settings, analytics),
      ),
    );
  }
}

Route<dynamic> onGenerateRoute(
  RouteSettings settings, [
  AnalyticsService analytics = const NoopAnalyticsService(),
]) {
  Route<dynamic> material(Widget page) =>
      MaterialPageRoute(builder: (_) => page, settings: settings);
  Route<dynamic> cupertino(Widget page) =>
      CupertinoPageRoute(builder: (_) => page, settings: settings);

  return switch (settings.name) {
    AppRoutes.home => material(const HomeMoviePage()),
    AppRoutes.popularMovies => cupertino(const PopularMoviesPage()),
    AppRoutes.topRatedMovies => cupertino(const TopRatedMoviesPage()),
    AppRoutes.movieDetail => material(
      MovieDetailPage(id: settings.arguments! as int),
    ),
    AppRoutes.searchMovies => cupertino(const SearchMoviesPage()),
    AppRoutes.watchlistMovies => material(const WatchlistMoviesPage()),
    AppRoutes.tvSeries => material(const TVSeriesHomePage()),
    AppRoutes.airingTodayTVSeries => material(
      const TVSeriesListPage(category: TVSeriesListCategory.airingToday),
    ),
    AppRoutes.popularTVSeries => material(
      const TVSeriesListPage(category: TVSeriesListCategory.popular),
    ),
    AppRoutes.topRatedTVSeries => material(
      const TVSeriesListPage(category: TVSeriesListCategory.topRated),
    ),
    AppRoutes.tvSeriesDetail => material(
      TVSeriesDetailPage(id: settings.arguments! as int),
    ),
    AppRoutes.searchTVSeries => material(const TVSeriesSearchPage()),
    AppRoutes.watchlistTVSeries => material(const TVSeriesWatchlistPage()),
    AppRoutes.about => material(AboutPage(analytics: analytics)),
    _ => material(
      const Scaffold(body: Center(child: Text('Page not found :('))),
    ),
  };
}
