// ignore_for_file: prefer_const_constructors

import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tv_series/src/presentation/widgets/tv_series_card.dart';
import 'package:tv_series/tv_series.dart';

import '../../helpers/bloc_mocks.dart';
import '../../helpers/fake_tv_series_repository.dart';

void main() {
  final fake = FakeTVSeriesRepository();
  late MockTVSeriesDetailBloc detail;
  late MockTVSeriesRecommendationsBloc recommendations;
  late MockTVSeriesWatchlistStatusBloc status;
  late MockTVSeasonBloc seasons;

  setUp(() {
    detail = MockTVSeriesDetailBloc();
    recommendations = MockTVSeriesRecommendationsBloc();
    status = MockTVSeriesWatchlistStatusBloc();
    seasons = MockTVSeasonBloc();
    when(
      () => detail.state,
    ).thenReturn(TVSeriesDetailLoaded(fake.sampleDetail));
    when(() => recommendations.state).thenReturn(const TVSeriesListInitial());
    when(() => status.state).thenReturn(const TVSeriesWatchlistStatusState());
    when(() => seasons.state).thenReturn(const TVSeasonState());
  });

  Widget buildPage() => testApp(
    page: TVSeriesDetailPage(id: 1399),
    providers: [
      BlocProvider<TVSeriesDetailBloc>.value(value: detail),
      BlocProvider<TVSeriesRecommendationsBloc>.value(value: recommendations),
      BlocProvider<TVSeriesWatchlistStatusBloc>.value(value: status),
      BlocProvider<TVSeasonBloc>.value(value: seasons),
    ],
  );

  Future<void> expandSeason(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Season 1'));
    await tester.pump();
    await tester.tap(find.text('Season 1'));
    await settle(tester);
  }

  testWidgets('requests every piece of data for the series', (tester) async {
    await tester.pumpWidget(buildPage());

    verify(() => detail.add(const FetchTVSeriesDetail(1399))).called(1);
    verify(
      () => recommendations.add(const FetchTVSeriesList(id: 1399)),
    ).called(1);
    verify(() => status.add(const LoadTVSeriesWatchlistStatus(1399))).called(1);
    verify(() => seasons.add(const ResetTVSeasons())).called(1);
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    when(() => detail.state).thenReturn(const TVSeriesDetailLoading());

    await tester.pumpWidget(buildPage());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows an error with retry', (tester) async {
    when(() => detail.state).thenReturn(const TVSeriesDetailError('Failed'));
    await tester.pumpWidget(buildPage());

    await tester.tap(find.text('Retry'));

    expect(find.text('Failed'), findsOneWidget);
    verify(() => detail.add(const FetchTVSeriesDetail(1399))).called(2);
  });

  testWidgets('shows poster, title, rating, synopsis and seasons', (
    tester,
  ) async {
    await tester.pumpWidget(buildPage());

    expect(find.text('Game of Thrones'), findsWidgets);
    expect(find.text('8.4'), findsOneWidget);
    expect(find.text('"Winter is coming."'), findsOneWidget);
    expect(
      find.text('Seven noble families fight for control.'),
      findsOneWidget,
    );
    expect(find.text('Seasons & Episodes'), findsOneWidget);
    expect(find.text('1 seasons • 2 episodes'), findsOneWidget);
    expect(find.text('Add to Watchlist'), findsOneWidget);
  });

  testWidgets('expanding a season requests its episodes', (tester) async {
    await tester.pumpWidget(buildPage());

    await expandSeason(tester);

    verify(
      () => seasons.add(const FetchTVSeason(seriesId: 1399, seasonNumber: 1)),
    ).called(1);
    expect(find.text('Expand to load episode information.'), findsOneWidget);
  });

  testWidgets('shows loaded episodes', (tester) async {
    when(
      () => seasons.state,
    ).thenReturn(TVSeasonState(seasons: {1: fake.sampleSeason}));
    await tester.pumpWidget(buildPage());

    await expandSeason(tester);

    expect(find.text('Winter Is Coming'), findsOneWidget);
    expect(find.text('1 episodes'), findsOneWidget);
  });

  testWidgets('shows season loading, error and empty states', (tester) async {
    when(
      () => seasons.state,
    ).thenReturn(const TVSeasonState(loadingSeasons: {1}));
    await tester.pumpWidget(buildPage());
    await expandSeason(tester);
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    when(
      () => seasons.state,
    ).thenReturn(const TVSeasonState(errors: {1: 'Season failed'}));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildPage());
    await expandSeason(tester);
    expect(find.text('Season failed'), findsOneWidget);

    when(() => seasons.state).thenReturn(
      TVSeasonState(
        seasons: {
          1: TVSeason(
            id: 1,
            name: 'Season 1',
            overview: '',
            posterPath: null,
            seasonNumber: 1,
            airDate: null,
            episodeCount: 0,
          ),
        },
      ),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildPage());
    await expandSeason(tester);
    expect(find.text('No episode details available.'), findsOneWidget);
  });

  testWidgets('shows a message when there is no season information', (
    tester,
  ) async {
    final detailWithoutSeasons = TVSeriesDetail(
      id: 1,
      name: 'Untitled',
      overview: '',
      posterPath: null,
      backdropPath: null,
      firstAirDate: null,
      lastAirDate: null,
      voteAverage: 0,
      voteCount: 0,
      numberOfSeasons: 0,
      numberOfEpisodes: 0,
      status: '',
      type: '',
      originalLanguage: '',
      originalName: '',
      tagline: '',
      genres: const [Genre(id: 1, name: 'Drama')],
      seasons: const [],
    );
    when(
      () => detail.state,
    ).thenReturn(TVSeriesDetailLoaded(detailWithoutSeasons));

    await tester.pumpWidget(buildPage());

    expect(find.text('Season information is not available.'), findsOneWidget);
    expect(find.text('No synopsis available.'), findsOneWidget);
    expect(find.text('Release date unknown'), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
  });

  testWidgets('watchlist button adds and removes the series', (tester) async {
    await tester.pumpWidget(buildPage());
    await tester.ensureVisible(find.text('Add to Watchlist'));
    await tester.pump();
    await tester.tap(find.text('Add to Watchlist'));
    verify(
      () => status.add(AddTVSeriesToWatchlist(fake.sampleDetail)),
    ).called(1);

    when(
      () => status.state,
    ).thenReturn(const TVSeriesWatchlistStatusState(isAddedToWatchlist: true));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildPage());
    await tester.ensureVisible(find.text('Remove from Watchlist'));
    await tester.pump();
    await tester.tap(find.text('Remove from Watchlist'));
    verify(
      () => status.add(RemoveTVSeriesFromWatchlist(fake.sampleDetail)),
    ).called(1);
  });

  testWidgets('shows a snackbar after a successful watchlist change', (
    tester,
  ) async {
    whenListen(
      status,
      Stream.value(
        const TVSeriesWatchlistStatusState(
          isAddedToWatchlist: true,
          message: 'Added to TV Series Watchlist',
        ),
      ),
      initialState: const TVSeriesWatchlistStatusState(),
    );

    await tester.pumpWidget(buildPage());
    await tester.pump();

    expect(find.text('Added to TV Series Watchlist'), findsOneWidget);
  });

  testWidgets('shows a dismissible dialog when the change fails', (
    tester,
  ) async {
    whenListen(
      status,
      Stream.value(
        const TVSeriesWatchlistStatusState(message: 'Failed', isFailure: true),
      ),
      initialState: const TVSeriesWatchlistStatusState(),
    );

    await tester.pumpWidget(buildPage());
    await tester.pump();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('shows recommendations and replaces the route on tap', (
    tester,
  ) async {
    when(
      () => recommendations.state,
    ).thenReturn(TVSeriesListLoaded([fake.sampleSeries]));
    await tester.pumpWidget(buildPage());

    final tile = find.byType(TVSeriesPosterTile);
    await tester.ensureVisible(tile);
    await tester.pump();
    await tester.tap(tile);
    await settle(tester);

    expectRoute(AppRoutes.tvSeriesDetail);
  });

  testWidgets('shows recommendation error and empty states', (tester) async {
    when(
      () => recommendations.state,
    ).thenReturn(const TVSeriesListError('No recommendations'));
    await tester.pumpWidget(buildPage());
    expect(find.text('No recommendations'), findsOneWidget);

    when(() => recommendations.state).thenReturn(const TVSeriesListLoaded([]));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildPage());
    await tester.pump();
    expect(find.text('No recommendations available.'), findsOneWidget);
  });
}
