part of 'movie_detail_bloc.dart';

sealed class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();
}

final class FetchMovieDetail extends MovieDetailEvent {
  const FetchMovieDetail(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
