import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/src/domain/entities/movie.dart';
import 'package:movie/src/domain/usecases/get_movie_recommendations.dart';
import 'package:movie/src/domain/usecases/get_now_playing_movies.dart';
import 'package:movie/src/domain/usecases/get_popular_movies.dart';
import 'package:movie/src/domain/usecases/get_top_rated_movies.dart';
import 'package:movie/src/domain/usecases/get_watchlist_movies.dart';
import 'package:movie/src/domain/usecases/search_movies.dart';
import 'package:rxdart/rxdart.dart';

part 'movie_list_event.dart';
part 'movie_list_state.dart';

/// Base bloc for every screen section that shows a list of movies.
///
/// Subclasses only decide where the list comes from by implementing [load].
abstract class MovieListBloc extends Bloc<MovieListEvent, MovieListState> {
  MovieListBloc() : super(const MovieListInitial()) {
    on<FetchMovieList>((event, emit) async {
      emit(const MovieListLoading());
      final result = await load(event);
      emit(
        result.fold(
          (failure) => MovieListError(failure.message),
          MovieListLoaded.new,
        ),
      );
    });
  }

  Future<Either<Failure, List<Movie>>> load(FetchMovieList event);
}

class NowPlayingMoviesBloc extends MovieListBloc {
  NowPlayingMoviesBloc(this._getNowPlayingMovies);

  final GetNowPlayingMovies _getNowPlayingMovies;

  @override
  Future<Either<Failure, List<Movie>>> load(FetchMovieList event) {
    return _getNowPlayingMovies.execute();
  }
}

class PopularMoviesBloc extends MovieListBloc {
  PopularMoviesBloc(this._getPopularMovies);

  final GetPopularMovies _getPopularMovies;

  @override
  Future<Either<Failure, List<Movie>>> load(FetchMovieList event) {
    return _getPopularMovies.execute();
  }
}

class TopRatedMoviesBloc extends MovieListBloc {
  TopRatedMoviesBloc(this._getTopRatedMovies);

  final GetTopRatedMovies _getTopRatedMovies;

  @override
  Future<Either<Failure, List<Movie>>> load(FetchMovieList event) {
    return _getTopRatedMovies.execute();
  }
}

class WatchlistMoviesBloc extends MovieListBloc {
  WatchlistMoviesBloc(this._getWatchlistMovies);

  final GetWatchlistMovies _getWatchlistMovies;

  @override
  Future<Either<Failure, List<Movie>>> load(FetchMovieList event) {
    return _getWatchlistMovies.execute();
  }
}

/// Loads the recommendations of the movie identified by
/// [FetchMovieList.id].
class MovieRecommendationsBloc extends MovieListBloc {
  MovieRecommendationsBloc(this._getMovieRecommendations);

  final GetMovieRecommendations _getMovieRecommendations;

  @override
  Future<Either<Failure, List<Movie>>> load(FetchMovieList event) {
    return _getMovieRecommendations.execute(event.id!);
  }
}

/// Searches movies while the user types. Queries are debounced so that the
/// API is only called once the user pauses typing, and stale requests are
/// dropped in favour of the latest query.
class SearchMoviesBloc extends Bloc<SearchMoviesEvent, MovieListState> {
  SearchMoviesBloc(this._searchMovies) : super(const MovieListInitial()) {
    on<SearchMoviesQueryChanged>(_onQueryChanged, transformer: _debounce());
  }

  static const debounceDuration = Duration(milliseconds: 500);

  final SearchMovies _searchMovies;

  Future<void> _onQueryChanged(
    SearchMoviesQueryChanged event,
    Emitter<MovieListState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(const MovieListInitial());
      return;
    }

    emit(const MovieListLoading());
    final result = await _searchMovies.execute(query);
    emit(
      result.fold(
        (failure) => MovieListError(failure.message),
        MovieListLoaded.new,
      ),
    );
  }

  EventTransformer<T> _debounce<T>() {
    return (events, mapper) =>
        events.debounceTime(debounceDuration).switchMap(mapper);
  }
}
