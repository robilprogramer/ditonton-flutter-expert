import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:core/core.dart';
import 'package:tv_series/src/data/datasources/tv_series_local_data_source.dart';
import 'package:tv_series/src/data/datasources/tv_series_remote_data_source.dart';
import 'package:tv_series/src/data/models/tv_series_model.dart';
import 'package:tv_series/src/data/models/tv_series_table.dart';
import 'package:tv_series/src/domain/entities/tv_season.dart';
import 'package:tv_series/src/domain/entities/tv_series.dart';
import 'package:tv_series/src/domain/entities/tv_series_detail.dart';
import 'package:tv_series/src/domain/repositories/tv_series_repository.dart';

class TVSeriesRepositoryImpl implements TVSeriesRepository {
  TVSeriesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  final TVSeriesRemoteDataSource remoteDataSource;
  final TVSeriesLocalDataSource localDataSource;

  static const listFailureMessage = 'Unable to load TV Series from the server.';
  static const detailFailureMessage = 'Unable to load TV Series detail.';
  static const seasonFailureMessage = 'Unable to load season episodes.';
  static const connectionFailureMessage = 'Failed to connect to the network.';
  static const sslFailureMessage = 'Certificate verification failed.';

  /// Runs a remote [request] and maps transport errors to [Failure]s.
  Future<Either<Failure, T>> _fromRemote<T>(
    Future<T> Function() request, {
    required String serverFailureMessage,
  }) async {
    try {
      return Right(await request());
    } on ServerException {
      return Left(ServerFailure(serverFailureMessage));
    } on SocketException {
      return const Left(ConnectionFailure(connectionFailureMessage));
    } on TlsException {
      return const Left(SSLFailure(sslFailureMessage));
    } catch (error) {
      return Left(ServerFailure(error.toString()));
    }
  }

  Future<Either<Failure, List<TVSeries>>> _getSeries(
    Future<List<TVSeriesModel>> Function() request,
  ) async {
    final result = await _fromRemote(
      request,
      serverFailureMessage: listFailureMessage,
    );
    return result.map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getAiringTodayTVSeries() {
    return _getSeries(remoteDataSource.getAiringTodayTVSeries);
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getPopularTVSeries() {
    return _getSeries(remoteDataSource.getPopularTVSeries);
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getTopRatedTVSeries() {
    return _getSeries(remoteDataSource.getTopRatedTVSeries);
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getTVSeriesRecommendations(int id) {
    return _getSeries(() => remoteDataSource.getTVSeriesRecommendations(id));
  }

  @override
  Future<Either<Failure, List<TVSeries>>> searchTVSeries(String query) {
    return _getSeries(() => remoteDataSource.searchTVSeries(query));
  }

  @override
  Future<Either<Failure, TVSeriesDetail>> getTVSeriesDetail(int id) async {
    final result = await _fromRemote(
      () => remoteDataSource.getTVSeriesDetail(id),
      serverFailureMessage: detailFailureMessage,
    );
    return result.map((model) => model.toEntity());
  }

  @override
  Future<Either<Failure, TVSeason>> getTVSeasonDetails(
    int id,
    int seasonNumber,
  ) async {
    final result = await _fromRemote(
      () => remoteDataSource.getTVSeasonDetails(id, seasonNumber),
      serverFailureMessage: seasonFailureMessage,
    );
    return result.map((model) => model.toEntity());
  }

  @override
  Future<Either<Failure, String>> saveTVWatchlist(TVSeriesDetail series) async {
    try {
      final message = await localDataSource.insertTVWatchlist(
        TVSeriesTable.fromEntity(series),
      );
      return Right(message);
    } on DatabaseException catch (error) {
      return Left(DatabaseFailure(error.message));
    } catch (error) {
      return Left(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> removeTVWatchlist(
    TVSeriesDetail series,
  ) async {
    try {
      final message = await localDataSource.removeTVWatchlist(
        TVSeriesTable.fromEntity(series),
      );
      return Right(message);
    } on DatabaseException catch (error) {
      return Left(DatabaseFailure(error.message));
    } catch (error) {
      return Left(DatabaseFailure(error.toString()));
    }
  }

  @override
  Future<bool> isAddedToTVWatchlist(int id) async {
    try {
      return await localDataSource.getTVSeriesById(id) != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Either<Failure, List<TVSeries>>> getTVWatchlist() async {
    try {
      final result = await localDataSource.getTVWatchlist();
      return Right(result.map((item) => item.toEntity()).toList());
    } on DatabaseException catch (error) {
      return Left(DatabaseFailure(error.message));
    } catch (error) {
      return Left(DatabaseFailure(error.toString()));
    }
  }
}
