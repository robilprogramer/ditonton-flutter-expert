import 'dart:convert';

import 'package:core/core.dart';
import 'package:http/http.dart' as http;
import 'package:movie/src/data/models/movie_detail_model.dart';
import 'package:movie/src/data/models/movie_model.dart';
import 'package:movie/src/data/models/movie_response.dart';

abstract class MovieRemoteDataSource {
  Future<List<MovieModel>> getNowPlayingMovies();
  Future<List<MovieModel>> getPopularMovies();
  Future<List<MovieModel>> getTopRatedMovies();
  Future<MovieDetailResponse> getMovieDetail(int id);
  Future<List<MovieModel>> getMovieRecommendations(int id);
  Future<List<MovieModel>> searchMovies(String query);
}

class MovieRemoteDataSourceImpl implements MovieRemoteDataSource {
  MovieRemoteDataSourceImpl({required this.client});

  final http.Client client;

  Uri _endpoint(String path, [Map<String, String>? parameters]) {
    return Uri.parse(
      '$tmdbBaseUrl$path',
    ).replace(queryParameters: {'api_key': tmdbApiKey, ...?parameters});
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await client.get(uri);
    if (response.statusCode != 200) {
      throw ServerException();
    }
    return json.decode(response.body) as Map<String, dynamic>;
  }

  Future<List<MovieModel>> _getMovies(Uri uri) async {
    return MovieResponse.fromJson(await _getJson(uri)).movieList;
  }

  @override
  Future<List<MovieModel>> getNowPlayingMovies() {
    return _getMovies(_endpoint('/movie/now_playing'));
  }

  @override
  Future<List<MovieModel>> getPopularMovies() {
    return _getMovies(_endpoint('/movie/popular'));
  }

  @override
  Future<List<MovieModel>> getTopRatedMovies() {
    return _getMovies(_endpoint('/movie/top_rated'));
  }

  @override
  Future<MovieDetailResponse> getMovieDetail(int id) async {
    return MovieDetailResponse.fromJson(
      await _getJson(_endpoint('/movie/$id')),
    );
  }

  @override
  Future<List<MovieModel>> getMovieRecommendations(int id) {
    return _getMovies(_endpoint('/movie/$id/recommendations'));
  }

  @override
  Future<List<MovieModel>> searchMovies(String query) {
    return _getMovies(_endpoint('/search/movie', {'query': query}));
  }
}
