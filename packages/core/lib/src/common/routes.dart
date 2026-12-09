/// Named routes shared across feature modules, so that one module can
/// navigate to another without importing it.
abstract final class AppRoutes {
  static const home = '/home';
  static const about = '/about';

  static const popularMovies = '/movie/popular';
  static const topRatedMovies = '/movie/top-rated';
  static const movieDetail = '/movie/detail';
  static const searchMovies = '/movie/search';
  static const watchlistMovies = '/movie/watchlist';

  static const tvSeries = '/tv-series';
  static const airingTodayTVSeries = '/tv-series/airing-today';
  static const popularTVSeries = '/tv-series/popular';
  static const topRatedTVSeries = '/tv-series/top-rated';
  static const tvSeriesDetail = '/tv-series/detail';
  static const searchTVSeries = '/tv-series/search';
  static const watchlistTVSeries = '/tv-series/watchlist';
}
