import 'dart:convert';

import 'package:tv_series/src/data/models/tv_season_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../json_reader.dart';

void main() {
  final jsonMap =
      json.decode(readJson('dummy_data/tv_season.json'))
          as Map<String, dynamic>;
  final model = TVSeasonModel.fromJson(jsonMap);

  test('parses season and its episodes', () {
    expect(model.seasonNumber, 1);
    expect(model.episodeCount, 10);
    expect(model.episodes, hasLength(2));
    expect(model.episodes.first.name, 'Winter Is Coming');
    expect(model.toEntity().episodes.first.episodeNumber, 1);
  });

  test('uses episode array length when episode_count is missing', () {
    final result = TVSeasonModel.fromJson({
      'season_number': 2,
      'episodes': [
        {'id': 1, 'name': 'Episode one'},
      ],
    });
    expect(result.episodeCount, 1);
    expect(result.episodes.single.episodeNumber, 0);
  });
}
