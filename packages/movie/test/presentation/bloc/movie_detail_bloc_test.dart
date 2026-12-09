import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:movie/movie.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/test_helper.mocks.dart';

void main() {
  late MockGetMovieDetail getMovieDetail;
  const id = 1;

  setUp(() => getMovieDetail = MockGetMovieDetail());

  test('initial state is MovieDetailInitial', () {
    expect(MovieDetailBloc(getMovieDetail).state, const MovieDetailInitial());
  });

  blocTest<MovieDetailBloc, MovieDetailState>(
    'emits [Loading, Loaded] when detail is gotten successfully',
    setUp: () => when(
      getMovieDetail.execute(id),
    ).thenAnswer((_) async => const Right(testMovieDetail)),
    build: () => MovieDetailBloc(getMovieDetail),
    act: (bloc) => bloc.add(const FetchMovieDetail(id)),
    expect: () => [
      const MovieDetailLoading(),
      const MovieDetailLoaded(testMovieDetail),
    ],
    verify: (_) => verify(getMovieDetail.execute(id)),
  );

  blocTest<MovieDetailBloc, MovieDetailState>(
    'emits [Loading, Error] when getting detail fails',
    setUp: () => when(
      getMovieDetail.execute(id),
    ).thenAnswer((_) async => const Left(ServerFailure('Server Failure'))),
    build: () => MovieDetailBloc(getMovieDetail),
    act: (bloc) => bloc.add(const FetchMovieDetail(id)),
    expect: () => [
      const MovieDetailLoading(),
      const MovieDetailError('Server Failure'),
    ],
  );

  test('events and states support value equality', () {
    expect(const FetchMovieDetail(1), const FetchMovieDetail(1));
    expect(const FetchMovieDetail(1).props, [1]);
    expect(const MovieDetailError('a').props, ['a']);
    expect(const MovieDetailLoaded(testMovieDetail).props, [testMovieDetail]);
  });
}
