import 'dart:convert';

import 'package:core/core.dart';
import 'package:tv_series/src/data/models/tv_season_model.dart';
import 'package:tv_series/src/data/models/tv_series_detail_model.dart';
import 'package:tv_series/src/data/models/tv_series_model.dart';
import 'package:tv_series/src/data/models/tv_series_response.dart';
import 'package:http/http.dart' as http;

abstract class TVSeriesRemoteDataSource {
  Future<List<TVSeriesModel>> getAiringTodayTVSeries();
  Future<List<TVSeriesModel>> getPopularTVSeries();
  Future<List<TVSeriesModel>> getTopRatedTVSeries();
  Future<TVSeriesDetailModel> getTVSeriesDetail(int id);
  Future<List<TVSeriesModel>> getTVSeriesRecommendations(int id);
  Future<List<TVSeriesModel>> searchTVSeries(String query);
  Future<TVSeasonModel> getTVSeasonDetails(int id, int seasonNumber);
}

class TVSeriesRemoteDataSourceImpl implements TVSeriesRemoteDataSource {
  TVSeriesRemoteDataSourceImpl({required this.client});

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
    final decoded = json.decode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw ServerException();
    }
    return decoded;
  }

  Future<List<TVSeriesModel>> _getList(String path) async {
    final json = await _getJson(_endpoint(path));
    return TVSeriesResponse.fromJson(json).tvSeries;
  }

  @override
  Future<List<TVSeriesModel>> getAiringTodayTVSeries() {
    return _getList('/tv/airing_today');
  }

  @override
  Future<List<TVSeriesModel>> getPopularTVSeries() => _getList('/tv/popular');

  @override
  Future<List<TVSeriesModel>> getTopRatedTVSeries() {
    return _getList('/tv/top_rated');
  }

  @override
  Future<TVSeriesDetailModel> getTVSeriesDetail(int id) async {
    return TVSeriesDetailModel.fromJson(await _getJson(_endpoint('/tv/$id')));
  }

  @override
  Future<List<TVSeriesModel>> getTVSeriesRecommendations(int id) {
    return _getList('/tv/$id/recommendations');
  }

  @override
  Future<List<TVSeriesModel>> searchTVSeries(String query) async {
    final json = await _getJson(
      _endpoint('/search/tv', {'query': query.trim()}),
    );
    return TVSeriesResponse.fromJson(json).tvSeries;
  }

  @override
  Future<TVSeasonModel> getTVSeasonDetails(int id, int seasonNumber) async {
    final json = await _getJson(_endpoint('/tv/$id/season/$seasonNumber'));
    return TVSeasonModel.fromJson(json);
  }
}
