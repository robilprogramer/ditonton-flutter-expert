import 'dart:convert';

import 'package:tv_series/src/data/models/tv_series_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../json_reader.dart';

void main() {
  final response =
      json.decode(readJson('dummy_data/tv_series.json'))
          as Map<String, dynamic>;
  final jsonMap =
      (response['results'] as List<dynamic>).first as Map<String, dynamic>;
  final model = TVSeriesModel.fromJson(jsonMap);

  test('parses TV Series API response and maps it to an entity', () {
    expect(model.id, 1399);
    expect(model.name, 'Game of Thrones');
    expect(model.firstAirDate, '2011-04-17');
    expect(model.voteAverage, 8.4);
    expect(model.genreIds, [18, 10765]);
    expect(model.toEntity().name, 'Game of Thrones');
  });

  test('uses safe defaults for optional and missing fields', () {
    final result = TVSeriesModel.fromJson({'id': 5});
    expect(result.name, '');
    expect(result.overview, '');
    expect(result.posterPath, isNull);
    expect(result.voteAverage, 0);
    expect(result.genreIds, isEmpty);
  });

  test('serializes model fields to TMDB JSON keys', () {
    final json = model.toJson();
    expect(json['name'], 'Game of Thrones');
    expect(json['first_air_date'], '2011-04-17');
    expect(json['genre_ids'], [18, 10765]);
  });
}
