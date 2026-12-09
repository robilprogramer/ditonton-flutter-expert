import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:movie/src/domain/entities/movie.dart';
import 'package:movie/src/domain/repositories/movie_repository.dart';

class GetWatchlistMovies {
  final MovieRepository _repository;

  GetWatchlistMovies(this._repository);

  Future<Either<Failure, List<Movie>>> execute() {
    return _repository.getWatchlistMovies();
  }
}
