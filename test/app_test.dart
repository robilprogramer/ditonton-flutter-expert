import 'package:core/core.dart';
import 'package:ditonton/about_page.dart';
import 'package:ditonton/app.dart';
import 'package:ditonton/firebase_setup.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:ditonton/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movie/movie.dart';
import 'package:tv_series/tv_series.dart';

const _emptyList = '{"page":1,"results":[],"total_pages":1,"total_results":0}';

/// In-memory watchlist storage so widget tests do not need sqflite.
class _FakeDatabaseHelper extends DatabaseHelper {
  @override
  Future<List<Map<String, dynamic>>> getWatchlistMovies() async => [];

  @override
  Future<Map<String, dynamic>?> getMovieById(int id) async => null;

  @override
  Future<List<Map<String, dynamic>>> getTVWatchlist() async => [];

  @override
  Future<Map<String, dynamic>?> getTVSeriesById(int id) async => null;
}

class _RecordingAnalytics extends NoopAnalyticsService {
  int crashes = 0;

  @override
  void testCrash() => crashes++;
}

void main() {
  setUp(() async {
    await di.locator.reset();
    di.init(
      httpClient: MockClient((_) async => http.Response(_emptyList, 200)),
      databaseHelper: _FakeDatabaseHelper(),
    );
  });

  testWidgets('MyApp starts on the movie home page', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.byType(HomeMoviePage), findsOneWidget);
    expect(find.text('Now Playing'), findsOneWidget);
  });

  group('routes', () {
    final cases = <(String, Object?, Type)>[
      (AppRoutes.home, null, HomeMoviePage),
      (AppRoutes.popularMovies, null, PopularMoviesPage),
      (AppRoutes.topRatedMovies, null, TopRatedMoviesPage),
      (AppRoutes.movieDetail, 1, MovieDetailPage),
      (AppRoutes.searchMovies, null, SearchMoviesPage),
      (AppRoutes.watchlistMovies, null, WatchlistMoviesPage),
      (AppRoutes.tvSeries, null, TVSeriesHomePage),
      (AppRoutes.airingTodayTVSeries, null, TVSeriesListPage),
      (AppRoutes.popularTVSeries, null, TVSeriesListPage),
      (AppRoutes.topRatedTVSeries, null, TVSeriesListPage),
      (AppRoutes.tvSeriesDetail, 1399, TVSeriesDetailPage),
      (AppRoutes.searchTVSeries, null, TVSeriesSearchPage),
      (AppRoutes.watchlistTVSeries, null, TVSeriesWatchlistPage),
      (AppRoutes.about, null, AboutPage),
    ];

    for (final (name, arguments, page) in cases) {
      testWidgets('$name opens $page', (tester) async {
        await tester.pumpWidget(const MyApp());
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));

        navigator.pushNamed(name, arguments: arguments);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(find.byType(page), findsOneWidget);
      });
    }

    testWidgets('unknown routes show a not found page', (tester) async {
      await tester.pumpWidget(const MyApp());

      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/x');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Page not found :('), findsOneWidget);
    });
  });

  group('AboutPage', () {
    testWidgets('debug button triggers a Crashlytics test crash', (
      tester,
    ) async {
      final analytics = _RecordingAnalytics();
      await tester.pumpWidget(
        MaterialApp(home: AboutPage(analytics: analytics)),
      );

      await tester.tap(find.text('Test Crashlytics'));

      expect(analytics.crashes, 1);
    });

    testWidgets('back button pops the page', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) => onGenerateRoute(settings),
          initialRoute: AppRoutes.about,
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(AboutPage), findsNothing);
    });
  });

  test('Firebase falls back to no-op analytics when not configured', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final analytics = await initializeFirebase();

    expect(analytics, isA<NoopAnalyticsService>());
  });

  testWidgets('main wires the pinned client and starts the app', (
    tester,
  ) async {
    await di.locator.reset();

    await tester.runAsync(app.main);
    await tester.pump();

    expect(di.locator<http.Client>(), isNot(isA<MockClient>()));
    expect(find.byType(HomeMoviePage), findsOneWidget);
  });
}
