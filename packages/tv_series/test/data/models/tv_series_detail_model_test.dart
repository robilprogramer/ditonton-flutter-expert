import 'dart:convert';

import 'package:tv_series/src/data/models/tv_series_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../json_reader.dart';

void main() {
  final jsonMap =
      json.decode(readJson('dummy_data/tv_series_detail.json'))
          as Map<String, dynamic>;
  final model = TVSeriesDetailModel.fromJson(jsonMap);

  test('parses TV Series detail, genres, and seasons', () {
    expect(model.id, 1399);
    expect(model.name, 'Game of Thrones');
    expect(model.numberOfSeasons, 8);
    expect(model.numberOfEpisodes, 73);
    expect(model.genres.first.name, 'Drama');
    expect(model.seasons.first.seasonNumber, 1);
    expect(model.toEntity().seasons.first.episodeCount, 10);
  });

  test('handles absent optional collections and values', () {
    final result = TVSeriesDetailModel.fromJson({'id': 12});
    expect(result.name, '');
    expect(result.genres, isEmpty);
    expect(result.seasons, isEmpty);
    expect(result.numberOfEpisodes, 0);
    expect(result.posterPath, isNull);
  });
}
