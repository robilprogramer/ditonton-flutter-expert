part of 'movie_watchlist_status_bloc.dart';

sealed class MovieWatchlistStatusEvent extends Equatable {
  const MovieWatchlistStatusEvent();
}

final class LoadMovieWatchlistStatus extends MovieWatchlistStatusEvent {
  const LoadMovieWatchlistStatus(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}

final class AddMovieToWatchlist extends MovieWatchlistStatusEvent {
  const AddMovieToWatchlist(this.movie);

  final MovieDetail movie;

  @override
  List<Object?> get props => [movie];
}

final class RemoveMovieFromWatchlist extends MovieWatchlistStatusEvent {
  const RemoveMovieFromWatchlist(this.movie);

  final MovieDetail movie;

  @override
  List<Object?> get props => [movie];
}
