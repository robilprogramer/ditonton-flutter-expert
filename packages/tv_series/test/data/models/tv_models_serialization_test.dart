import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tv_series/src/data/models/tv_season_model.dart';
import 'package:tv_series/src/data/models/tv_series_detail_model.dart';
import 'package:tv_series/src/data/models/tv_series_response.dart';

import '../../json_reader.dart';

Map<String, dynamic> _read(String name) =>
    json.decode(readJson('dummy_data/$name')) as Map<String, dynamic>;

void main() {
  test('TV Series models parsed from the same JSON are equal', () {
    final list = _read('tv_series.json');
    final detail = _read('tv_series_detail.json');
    final season = _read('tv_season.json');

    expect(TVSeriesResponse.fromJson(list), TVSeriesResponse.fromJson(list));
    expect(
      TVSeriesResponse.fromJson(list).tvSeries.first,
      TVSeriesResponse.fromJson(list).tvSeries.first,
    );
    expect(
      TVSeriesDetailModel.fromJson(detail),
      TVSeriesDetailModel.fromJson(detail),
    );
    expect(TVSeasonModel.fromJson(season), TVSeasonModel.fromJson(season));
    expect(
      TVSeasonModel.fromJson(season).episodes.first,
      TVSeasonModel.fromJson(season).episodes.first,
    );
  });

  test('models with different data are not equal', () {
    final detail = _read('tv_series_detail.json');
    final other = {...detail, 'id': 1};

    expect(
      TVSeriesDetailModel.fromJson(detail),
      isNot(TVSeriesDetailModel.fromJson(other)),
    );
  });
}
