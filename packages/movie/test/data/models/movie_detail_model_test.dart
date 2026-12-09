import 'dart:convert';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie/src/data/models/movie_detail_model.dart';

import '../../json_reader.dart';

void main() {
  final json =
      jsonDecode(readJson('dummy_data/movie_detail.json'))
          as Map<String, dynamic>;

  test('fromJson parses the TMDB movie detail response', () {
    final model = MovieDetailResponse.fromJson(json);

    expect(model.id, json['id']);
    expect(model.title, json['title']);
    expect(model.genres.first, isA<GenreModel>());
  });

  test('toJson returns the same fields that were parsed', () {
    final model = MovieDetailResponse.fromJson(json);

    final result = model.toJson();

    expect(MovieDetailResponse.fromJson(result), model);
    expect(result['title'], json['title']);
    expect(result['genres'], isA<List<dynamic>>());
  });

  test('toEntity maps to a MovieDetail entity', () {
    final entity = MovieDetailResponse.fromJson(json).toEntity();

    expect(entity.id, json['id']);
    expect(entity.genres.first.name, isNotEmpty);
  });
}
