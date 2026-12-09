import 'dart:io';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:movie/src/data/datasources/movie_local_data_source.dart';
import 'package:movie/src/data/datasources/movie_remote_data_source.dart';
import 'package:movie/src/data/models/movie_model.dart';
import 'package:movie/src/data/models/movie_table.dart';
import 'package:movie/src/domain/entities/movie.dart';
import 'package:movie/src/domain/entities/movie_detail.dart';
import 'package:movie/src/domain/repositories/movie_repository.dart';

class MovieRepositoryImpl implements MovieRepository {
  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  static const serverFailureMessage = 'Failed to load data from the server';
  static const connectionFailureMessage = 'Failed to connect to the network';
  static const sslFailureMessage = 'Certificate verification failed';

  final MovieRemoteDataSource remoteDataSource;
  final MovieLocalDataSource localDataSource;

  /// Runs a remote [request] and maps transport errors to [Failure]s.
  Future<Either<Failure, T>> _fromRemote<T>(
    Future<T> Function() request,
  ) async {
    try {
      return Right(await request());
    } on ServerException {
      return const Left(ServerFailure(serverFailureMessage));
    } on SocketException {
      return const Left(ConnectionFailure(connectionFailureMessage));
    } on TlsException {
      return const Left(SSLFailure(sslFailureMessage));
    } on Object {
      // Unexpected payloads (e.g. malformed JSON) must not crash the app.
      return const Left(ServerFailure(serverFailureMessage));
    }
  }

  Future<Either<Failure, List<Movie>>> _getMovies(
    Future<List<MovieModel>> Function() request,
  ) async {
    final result = await _fromRemote(request);
    return result.map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, List<Movie>>> getNowPlayingMovies() {
    return _getMovies(remoteDataSource.getNowPlayingMovies);
  }

  @override
  Future<Either<Failure, List<Movie>>> getPopularMovies() {
    return _getMovies(remoteDataSource.getPopularMovies);
  }

  @override
  Future<Either<Failure, List<Movie>>> getTopRatedMovies() {
    return _getMovies(remoteDataSource.getTopRatedMovies);
  }

  @override
  Future<Either<Failure, List<Movie>>> getMovieRecommendations(int id) {
    return _getMovies(() => remoteDataSource.getMovieRecommendations(id));
  }

  @override
  Future<Either<Failure, List<Movie>>> searchMovies(String query) {
    return _getMovies(() => remoteDataSource.searchMovies(query));
  }

  @override
  Future<Either<Failure, MovieDetail>> getMovieDetail(int id) async {
    final result = await _fromRemote(() => remoteDataSource.getMovieDetail(id));
    return result.map((model) => model.toEntity());
  }

  @override
  Future<Either<Failure, String>> saveWatchlist(MovieDetail movie) async {
    try {
      final result = await localDataSource.insertWatchlist(
        MovieTable.fromEntity(movie),
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, String>> removeWatchlist(MovieDetail movie) async {
    try {
      final result = await localDataSource.removeWatchlist(
        MovieTable.fromEntity(movie),
      );
      return Right(result);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<bool> isAddedToWatchlist(int id) async {
    final result = await localDataSource.getMovieById(id);
    return result != null;
  }

  @override
  Future<Either<Failure, List<Movie>>> getWatchlistMovies() async {
    final result = await localDataSource.getWatchlistMovies();
    return Right(result.map((data) => data.toEntity()).toList());
  }
}
