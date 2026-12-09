// ignore_for_file: prefer_const_constructors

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
  final series = FakeTVSeriesRepository().sampleSeries;
  late MockAiringTodayTVSeriesBloc airingToday;
  late MockPopularTVSeriesBloc popular;
  late MockTopRatedTVSeriesBloc topRated;
  late MockWatchlistTVSeriesBloc watchlist;
  late MockSearchTVSeriesBloc search;

  setUp(() {
    airingToday = MockAiringTodayTVSeriesBloc();
    popular = MockPopularTVSeriesBloc();
    topRated = MockTopRatedTVSeriesBloc();
    watchlist = MockWatchlistTVSeriesBloc();
    search = MockSearchTVSeriesBloc();
    for (final bloc in [airingToday, popular, topRated, watchlist, search]) {
      when(() => bloc.state).thenReturn(const TVSeriesListInitial());
    }
  });

  List<BlocProvider> providers() => [
    BlocProvider<AiringTodayTVSeriesBloc>.value(value: airingToday),
    BlocProvider<PopularTVSeriesBloc>.value(value: popular),
    BlocProvider<TopRatedTVSeriesBloc>.value(value: topRated),
    BlocProvider<WatchlistTVSeriesBloc>.value(value: watchlist),
    BlocProvider<SearchTVSeriesBloc>.value(value: search),
  ];

  group('TVSeriesHomePage', () {
    testWidgets('loads and displays the three required categories', (
      tester,
    ) async {
      when(() => airingToday.state).thenReturn(TVSeriesListLoaded([series]));
      when(() => popular.state).thenReturn(const TVSeriesListLoaded([]));
      when(() => topRated.state).thenReturn(const TVSeriesListError('Failed'));

      await tester.pumpWidget(
        testApp(page: TVSeriesHomePage(), providers: providers()),
      );

      verify(() => airingToday.add(const FetchTVSeriesList())).called(1);
      verify(() => popular.add(const FetchTVSeriesList())).called(1);
      verify(() => topRated.add(const FetchTVSeriesList())).called(1);
      expect(find.text('Airing Today'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.text('Game of Thrones'), findsOneWidget);
      expect(find.text('No Popular TV Series available.'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
    });

    testWidgets('shows progress while loading', (tester) async {
      when(() => airingToday.state).thenReturn(const TVSeriesListLoading());

      await tester.pumpWidget(
        testApp(page: TVSeriesHomePage(), providers: providers()),
      );

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('pull to refresh reloads every category', (tester) async {
      when(() => airingToday.state).thenReturn(TVSeriesListLoaded([series]));
      await tester.pumpWidget(
        testApp(page: TVSeriesHomePage(), providers: providers()),
      );

      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, 400),
        1000,
      );
      await settle(tester);
      await settle(tester);

      verify(() => airingToday.add(const FetchTVSeriesList())).called(2);
    });

    for (final (index, route) in [
      (0, AppRoutes.airingTodayTVSeries),
      (1, AppRoutes.popularTVSeries),
      (2, AppRoutes.topRatedTVSeries),
    ]) {
      testWidgets('See all #$index opens $route', (tester) async {
        await tester.pumpWidget(
          testApp(page: TVSeriesHomePage(), providers: providers()),
        );

        await tester.tap(find.text('See all').at(index));
        await settle(tester);

        expectRoute(route);
      });
    }

    for (final (tooltip, route) in [
      ('Search TV Series', AppRoutes.searchTVSeries),
      ('TV Series Watchlist', AppRoutes.watchlistTVSeries),
    ]) {
      testWidgets('$tooltip action opens $route', (tester) async {
        await tester.pumpWidget(
          testApp(page: TVSeriesHomePage(), providers: providers()),
        );

        await tester.tap(find.byTooltip(tooltip));
        await settle(tester);

        expectRoute(route);
      });
    }

    testWidgets('tapping a poster opens the detail page', (tester) async {
      when(() => airingToday.state).thenReturn(TVSeriesListLoaded([series]));
      await tester.pumpWidget(
        testApp(page: TVSeriesHomePage(), providers: providers()),
      );

      await tester.tap(find.byType(TVSeriesPosterTile));
      await settle(tester);

      expectRoute(AppRoutes.tvSeriesDetail);
    });
  });

  group('TVSeriesListPage', () {
    for (final (category, getBloc) in [
      (TVSeriesListCategory.airingToday, () => airingToday),
      (TVSeriesListCategory.popular, () => popular),
      (TVSeriesListCategory.topRated, () => topRated),
    ]) {
      testWidgets('${category.name} shows its list', (tester) async {
        final bloc = getBloc() as TVSeriesListBloc;
        when(() => bloc.state).thenReturn(TVSeriesListLoaded([series]));

        await tester.pumpWidget(
          testApp(
            page: TVSeriesListPage(category: category),
            providers: providers(),
          ),
        );

        verify(() => bloc.add(const FetchTVSeriesList())).called(1);
        expect(find.text(category.title), findsOneWidget);
        expect(find.byType(TVSeriesCard), findsOneWidget);
      });
    }

    testWidgets('shows an error with retry', (tester) async {
      when(() => popular.state).thenReturn(const TVSeriesListError('Failed'));
      await tester.pumpWidget(
        testApp(
          page: TVSeriesListPage(category: TVSeriesListCategory.popular),
          providers: providers(),
        ),
      );

      await tester.tap(find.text('Retry'));

      verify(() => popular.add(const FetchTVSeriesList())).called(2);
    });

    testWidgets('shows loading and empty states', (tester) async {
      when(() => topRated.state).thenReturn(const TVSeriesListLoading());
      await tester.pumpWidget(
        testApp(
          page: TVSeriesListPage(category: TVSeriesListCategory.topRated),
          providers: providers(),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      when(() => topRated.state).thenReturn(const TVSeriesListLoaded([]));
      await tester.pumpWidget(
        testApp(
          page: TVSeriesListPage(category: TVSeriesListCategory.popular),
          providers: providers(),
        ),
      );
    });

    testWidgets('pull to refresh reloads the category', (tester) async {
      when(() => popular.state).thenReturn(TVSeriesListLoaded([series]));
      await tester.pumpWidget(
        testApp(
          page: TVSeriesListPage(category: TVSeriesListCategory.popular),
          providers: providers(),
        ),
      );

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await settle(tester);
      await settle(tester);

      verify(() => popular.add(const FetchTVSeriesList())).called(2);
    });

    testWidgets('tapping a card opens the detail page', (tester) async {
      when(() => popular.state).thenReturn(TVSeriesListLoaded([series]));
      await tester.pumpWidget(
        testApp(
          page: TVSeriesListPage(category: TVSeriesListCategory.popular),
          providers: providers(),
        ),
      );

      await tester.tap(find.byType(TVSeriesCard));
      await settle(tester);

      expectRoute(AppRoutes.tvSeriesDetail);
    });
  });

  group('TVSeriesSearchPage', () {
    testWidgets('sends the typed query and shows the hint', (tester) async {
      await tester.pumpWidget(
        testApp(page: TVSeriesSearchPage(), providers: providers()),
      );

      await tester.enterText(find.byType(TextField), 'Thrones');

      verify(
        () => search.add(const SearchTVSeriesQueryChanged('Thrones')),
      ).called(1);
      expect(find.text('Search TV Series by title.'), findsOneWidget);
    });

    testWidgets('shows results', (tester) async {
      when(() => search.state).thenReturn(TVSeriesListLoaded([series]));

      await tester.pumpWidget(
        testApp(page: TVSeriesSearchPage(), providers: providers()),
      );

      expect(find.byType(TVSeriesCard), findsOneWidget);
    });

    testWidgets('shows a message when nothing is found', (tester) async {
      when(() => search.state).thenReturn(const TVSeriesListLoaded([]));

      await tester.pumpWidget(
        testApp(page: TVSeriesSearchPage(), providers: providers()),
      );

      expect(find.text('No results found.'), findsOneWidget);
    });

    testWidgets('shows errors', (tester) async {
      when(
        () => search.state,
      ).thenReturn(const TVSeriesListError('Failed to search'));

      await tester.pumpWidget(
        testApp(page: TVSeriesSearchPage(), providers: providers()),
      );

      expect(find.text('Failed to search'), findsOneWidget);
    });
  });

  group('TVSeriesWatchlistPage', () {
    testWidgets('shows an empty message', (tester) async {
      when(() => watchlist.state).thenReturn(const TVSeriesListLoaded([]));

      await tester.pumpWidget(
        testApp(
          page: TVSeriesWatchlistPage(),
          providers: providers(),
          observers: [routeObserver],
        ),
      );

      expect(find.text('Your TV Series watchlist is empty.'), findsOneWidget);
    });

    testWidgets('reloads after returning from another page', (tester) async {
      when(() => watchlist.state).thenReturn(TVSeriesListLoaded([series]));
      await tester.pumpWidget(
        testApp(
          page: TVSeriesWatchlistPage(),
          providers: providers(),
          observers: [routeObserver],
        ),
      );

      await tester.tap(find.byType(TVSeriesCard));
      await settle(tester);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await settle(tester);

      verify(() => watchlist.add(const FetchTVSeriesList())).called(2);
    });

    testWidgets('pull to refresh reloads the watchlist', (tester) async {
      when(() => watchlist.state).thenReturn(TVSeriesListLoaded([series]));
      await tester.pumpWidget(
        testApp(
          page: TVSeriesWatchlistPage(),
          providers: providers(),
          observers: [routeObserver],
        ),
      );

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await settle(tester);
      await settle(tester);

      verify(() => watchlist.add(const FetchTVSeriesList())).called(2);
    });
  });

  group('TVSeriesPoster', () {
    testWidgets('shows a placeholder without a poster path', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: TVSeriesPoster(null, width: 50, height: 50)),
      );

      expect(find.byIcon(Icons.tv), findsOneWidget);
    });

    testWidgets('loads a network image for a poster path', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: TVSeriesPoster('/poster.jpg', width: 50)),
      );

      expect(find.byType(TVSeriesPoster), findsOneWidget);
    });
  });
}
