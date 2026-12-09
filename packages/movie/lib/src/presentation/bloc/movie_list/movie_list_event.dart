part of 'movie_list_bloc.dart';

sealed class MovieListEvent extends Equatable {
  const MovieListEvent();
}

/// Requests a (re)load of a movie list. [id] is only used by lists that
/// belong to a single movie, such as recommendations.
final class FetchMovieList extends MovieListEvent {
  const FetchMovieList({this.id});

  final int? id;

  @override
  List<Object?> get props => [id];
}

sealed class SearchMoviesEvent extends Equatable {
  const SearchMoviesEvent();
}

final class SearchMoviesQueryChanged extends SearchMoviesEvent {
  const SearchMoviesQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
