// Pages are normally created with `const`, which runs their constructors at
// compile time. Creating them at runtime here keeps the constructors in the
// coverage report.
// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie/movie.dart';

void main() {
  test('pages can be created with a key', () {
    const key = Key('page');
    expect(HomeMoviePage(key: key).key, key);
    expect(PopularMoviesPage(key: key).key, key);
    expect(TopRatedMoviesPage(key: key).key, key);
    expect(SearchMoviesPage(key: key).key, key);
    expect(WatchlistMoviesPage(key: key).key, key);
    expect(MovieDetailPage(key: key, id: 1).id, 1);
  });
}
