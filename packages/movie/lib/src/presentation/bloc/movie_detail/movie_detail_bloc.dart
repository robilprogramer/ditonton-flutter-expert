import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/src/domain/entities/movie_detail.dart';
import 'package:movie/src/domain/usecases/get_movie_detail.dart';

part 'movie_detail_event.dart';
part 'movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  MovieDetailBloc(this._getMovieDetail) : super(const MovieDetailInitial()) {
    on<FetchMovieDetail>((event, emit) async {
      emit(const MovieDetailLoading());
      final result = await _getMovieDetail.execute(event.id);
      emit(
        result.fold(
          (failure) => MovieDetailError(failure.message),
          MovieDetailLoaded.new,
        ),
      );
    });
  }

  final GetMovieDetail _getMovieDetail;
}
