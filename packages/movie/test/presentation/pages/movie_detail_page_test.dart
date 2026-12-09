import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie/movie.dart';

import '../../dummy_data/dummy_objects.dart';
import '../../helpers/bloc_mocks.dart';

void main() {
  late MockMovieDetailBloc detail;
  late MockMovieRecommendationsBloc recommendations;
  late MockMovieWatchlistStatusBloc status;

  setUp(() {
    detail = MockMovieDetailBloc();
    recommendations = MockMovieRecommendationsBloc();
    status = MockMovieWatchlistStatusBloc();
    when(() => recommendations.state).thenReturn(const MovieListInitial());
    when(() => status.state).thenReturn(const MovieWatchlistStatusState());
  });

  Widget buildPage() => testApp(
    page: const MovieDetailPage(id: 1),
    providers: [
      BlocProvider<MovieDetailBloc>.value(value: detail),
      BlocProvider<MovieRecommendationsBloc>.value(value: recommendations),
      BlocProvider<MovieWatchlistStatusBloc>.value(value: status),
    ],
  );

  testWidgets('requests detail, recommendations and watchlist status', (
    tester,
  ) async {
    when(() => detail.state).thenReturn(const MovieDetailLoading());

    await tester.pumpWidget(buildPage());

    verify(() => detail.add(const FetchMovieDetail(1))).called(1);
    verify(() => recommendations.add(const FetchMovieList(id: 1))).called(1);
    verify(() => status.add(const LoadMovieWatchlistStatus(1))).called(1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the detail with recommendations', (tester) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    when(
      () => recommendations.state,
    ).thenReturn(MovieListLoaded(testMovieList));

    await tester.pumpWidget(buildPage());

    expect(find.text('title'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('2h 0m'), findsOneWidget);
    expect(find.byType(MoviePosterList), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('shows an error with a retry button', (tester) async {
    when(() => detail.state).thenReturn(const MovieDetailError('Failed'));

    await tester.pumpWidget(buildPage());
    await tester.tap(find.text('Retry'));

    expect(find.text('Failed'), findsOneWidget);
    verify(() => detail.add(const FetchMovieDetail(1))).called(2);
  });

  testWidgets('watchlist button adds the movie when it is not saved', (
    tester,
  ) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));

    await tester.pumpWidget(buildPage());
    await tester.tap(find.byType(FilledButton));

    verify(
      () => status.add(const AddMovieToWatchlist(testMovieDetail)),
    ).called(1);
  });

  testWidgets('watchlist button removes the movie when it is saved', (
    tester,
  ) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    when(
      () => status.state,
    ).thenReturn(const MovieWatchlistStatusState(isAddedToWatchlist: true));

    await tester.pumpWidget(buildPage());
    expect(find.byIcon(Icons.check), findsOneWidget);
    await tester.tap(find.byType(FilledButton));

    verify(
      () => status.add(const RemoveMovieFromWatchlist(testMovieDetail)),
    ).called(1);
  });

  testWidgets('shows a snackbar after a successful watchlist change', (
    tester,
  ) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    whenListen(
      status,
      Stream.value(
        const MovieWatchlistStatusState(
          isAddedToWatchlist: true,
          message: 'Added to Watchlist',
        ),
      ),
      initialState: const MovieWatchlistStatusState(),
    );

    await tester.pumpWidget(buildPage());
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Added to Watchlist'), findsOneWidget);
  });

  testWidgets('shows a dialog when the watchlist change fails', (tester) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    whenListen(
      status,
      Stream.value(
        const MovieWatchlistStatusState(message: 'Failed', isFailure: true),
      ),
      initialState: const MovieWatchlistStatusState(),
    );

    await tester.pumpWidget(buildPage());
    await tester.pump();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Failed'), findsOneWidget);
  });

  testWidgets('recommendation tap replaces the route', (tester) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    when(
      () => recommendations.state,
    ).thenReturn(MovieListLoaded(testMovieList));

    await tester.pumpWidget(buildPage());
    final poster = find.descendant(
      of: find.byType(MoviePosterList),
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(poster);
    await tester.tap(poster);
    await tester.pumpAndSettle();

    expectRoute(AppRoutes.movieDetail);
  });

  testWidgets('recommendation errors are displayed', (tester) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    when(
      () => recommendations.state,
    ).thenReturn(const MovieListError('No recommendations'));

    await tester.pumpWidget(buildPage());

    expect(find.text('No recommendations'), findsOneWidget);
  });

  testWidgets('back button pops the page', (tester) async {
    when(
      () => detail.state,
    ).thenReturn(const MovieDetailLoaded(testMovieDetail));
    await tester.pumpWidget(
      testApp(
        page: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const MovieDetailPage(id: 1),
              ),
            ),
            child: const Text('open'),
          ),
        ),
        providers: [
          BlocProvider<MovieDetailBloc>.value(value: detail),
          BlocProvider<MovieRecommendationsBloc>.value(value: recommendations),
          BlocProvider<MovieWatchlistStatusBloc>.value(value: status),
        ],
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('open'), findsOneWidget);
  });

  test('formats genres and durations', () {
    expect(
      DetailContent.showGenres(const [
        Genre(id: 1, name: 'Action'),
        Genre(id: 2, name: 'Drama'),
      ]),
      'Action, Drama',
    );
    expect(DetailContent.showGenres(const []), '');
    expect(DetailContent.showDuration(45), '45m');
    expect(DetailContent.showDuration(125), '2h 5m');
  });
}
