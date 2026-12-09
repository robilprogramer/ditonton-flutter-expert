import 'package:tv_series/src/data/models/tv_series_table.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_tv_series_repository.dart';

void main() {
  final repository = FakeTVSeriesRepository();

  test('converts detail entity to a local database row', () {
    final table = TVSeriesTable.fromEntity(repository.sampleDetail);
    expect(table.id, 1399);
    expect(table.name, 'Game of Thrones');
    expect(table.toJson()['voteAverage'], 8.4);
  });

  test('restores a TV Series entity from a database row', () {
    final table = TVSeriesTable.fromMap({
      'id': 1399,
      'name': 'Game of Thrones',
      'overview': 'Seven noble families fight for control.',
      'posterPath': '/poster.jpg',
      'backdropPath': '/backdrop.jpg',
      'firstAirDate': '2011-04-17',
      'voteAverage': 8.4,
    });
    expect(table.toEntity().name, 'Game of Thrones');
    expect(table.toEntity().voteAverage, 8.4);
  });
}
