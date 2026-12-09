import 'package:core/core.dart';
import 'package:ditonton/app.dart';
import 'package:ditonton/injection.dart' as di;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';

/// JSON fixtures are embedded here (instead of being read with `dart:io`)
/// because integration tests run on a device/emulator, where the host's
/// `test/` directory is not available on the file system.
const _tvSeriesListJson = '''
{
  "page": 1,
  "results": [
    {
      "adult": false,
      "backdrop_path": null,
      "genre_ids": [18, 10765],
      "id": 1399,
      "origin_country": ["US"],
      "original_language": "en",
      "original_name": "Game of Thrones",
      "overview": "Seven noble families fight for control.",
      "popularity": 320.5,
      "poster_path": null,
      "first_air_date": "2011-04-17",
      "name": "Game of Thrones",
      "vote_average": 8.4,
      "vote_count": 22000
    }
  ],
  "total_pages": 1,
  "total_results": 1
}
''';

const _tvSeriesDetailJson = '''
{
  "adult": false,
  "backdrop_path": null,
  "created_by": [],
  "episode_run_time": [60],
  "first_air_date": "2011-04-17",
  "genres": [
    {"id": 18, "name": "Drama"},
    {"id": 10765, "name": "Sci-Fi & Fantasy"}
  ],
  "homepage": "https://example.com",
  "id": 1399,
  "in_production": false,
  "languages": ["en"],
  "last_air_date": "2019-05-19",
  "last_episode_to_air": null,
  "name": "Game of Thrones",
  "next_episode_to_air": null,
  "number_of_episodes": 73,
  "number_of_seasons": 8,
  "origin_country": ["US"],
  "original_language": "en",
  "original_name": "Game of Thrones",
  "overview": "Seven noble families fight for control.",
  "popularity": 320.5,
  "poster_path": null,
  "production_companies": [],
  "seasons": [
    {
      "air_date": "2011-04-17",
      "episode_count": 10,
      "id": 3624,
      "name": "Season 1",
      "overview": "The first season.",
      "poster_path": null,
      "season_number": 1,
      "vote_average": 8.2
    }
  ],
  "status": "Ended",
  "tagline": "Winter is coming.",
  "type": "Scripted",
  "vote_average": 8.4,
  "vote_count": 22000
}
''';

const _tvSeasonJson = '''
{
  "id": 3624,
  "name": "Season 1",
  "overview": "The first season.",
  "air_date": "2011-04-17",
  "poster_path": null,
  "season_number": 1,
  "episodes": [
    {
      "id": 63056,
      "name": "Winter Is Coming",
      "overview": "A long summer ends.",
      "episode_number": 1,
      "season_number": 1,
      "air_date": "2011-04-17",
      "still_path": null,
      "vote_average": 8.2
    },
    {
      "id": 63057,
      "name": "The Kingsroad",
      "overview": "The royal party travels south.",
      "episode_number": 2,
      "season_number": 1,
      "air_date": "2011-04-24",
      "still_path": null,
      "vote_average": 8.1
    }
  ],
  "vote_average": 8.0
}
''';

const _emptyResultsJson =
    '{"page":1,"results":[],"total_pages":1,"total_results":0}';

http.Client _buildMockClient() {
  return MockClient((request) async {
    final path = request.url.path;
    if (path.startsWith('/3/movie/') || path.startsWith('/3/search/')) {
      return http.Response(_emptyResultsJson, 200);
    }
    if (path == '/3/tv/airing_today' ||
        path == '/3/tv/popular' ||
        path == '/3/tv/top_rated' ||
        path == '/3/tv/1399/recommendations') {
      return http.Response(_tvSeriesListJson, 200);
    }
    if (path == '/3/tv/1399') {
      return http.Response(_tvSeriesDetailJson, 200);
    }
    if (path == '/3/tv/1399/season/1') {
      return http.Response(_tvSeasonJson, 200);
    }
    return http.Response('Not Found', 404);
  });
}

/// Pumps frames until [finder] matches at least one widget, or fails after
/// [timeout]. Avoids flaky fixed delays (real async work such as sqflite
/// can take a variable amount of time on a device).
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String testDatabasePath;

  setUpAll(() async {
    final databaseDirectory = await getDatabasesPath();
    testDatabasePath = '$databaseDirectory/ditonton_navigation_test.db';
    await deleteDatabase(testDatabasePath);
  });
  tearDownAll(() => deleteDatabase(testDatabasePath));

  testWidgets(
    'user can browse TV Series, open episodes, and save a watchlist item',
    (tester) async {
      final client = _buildMockClient();

      // Same wiring as main(), but with a fake TMDB API so the scenario is
      // deterministic and works offline.
      await di.locator.reset();
      di.init(
        httpClient: client,
        databaseHelper: DatabaseHelper(path: testDatabasePath),
      );
      runApp(const MyApp());

      // Open the drawer and navigate to the TV Series page.
      await pumpUntilFound(tester, find.byIcon(Icons.menu));
      await tester.tap(find.byIcon(Icons.menu));
      await pumpUntilFound(tester, find.text('TV Series'));
      await tester.tap(find.text('TV Series'));

      await pumpUntilFound(tester, find.text('Airing Today'));
      await pumpUntilFound(tester, find.text('Game of Thrones'));
      expect(find.text('Airing Today'), findsOneWidget);
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Top Rated'), findsOneWidget);
      expect(find.text('Game of Thrones'), findsWidgets);

      // Open the detail page.
      await tester.tap(find.text('Game of Thrones').first);
      await pumpUntilFound(tester, find.text('Seasons & Episodes'));
      expect(find.text('Seasons & Episodes'), findsOneWidget);

      // Expand the first season and load the episodes.
      final seasonTile = find.text('Season 1');
      await tester.ensureVisible(seasonTile);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(seasonTile);
      await pumpUntilFound(tester, find.text('Winter Is Coming'));
      expect(find.text('Winter Is Coming'), findsOneWidget);

      // Add the series to the watchlist.
      final addButton = find.text('Add to Watchlist');
      await tester.ensureVisible(addButton);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(addButton);
      await pumpUntilFound(tester, find.text('Added to TV Series Watchlist'));
      expect(find.text('Added to TV Series Watchlist'), findsOneWidget);
      expect(find.text('Remove from Watchlist'), findsOneWidget);

      // Go back and open the TV Series watchlist.
      await tester.pageBack();
      await pumpUntilFound(tester, find.byTooltip('TV Series Watchlist'));
      await tester.tap(find.byTooltip('TV Series Watchlist'));
      await pumpUntilFound(tester, find.byType(Card));
      expect(find.text('TV Series Watchlist'), findsOneWidget);
      expect(find.text('Game of Thrones'), findsOneWidget);

      client.close();
    },
  );
}
