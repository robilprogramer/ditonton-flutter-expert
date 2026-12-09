import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tv_series/tv_series.dart';

class MockAiringTodayTVSeriesBloc
    extends MockBloc<TVSeriesListEvent, TVSeriesListState>
    implements AiringTodayTVSeriesBloc {}

class MockPopularTVSeriesBloc
    extends MockBloc<TVSeriesListEvent, TVSeriesListState>
    implements PopularTVSeriesBloc {}

class MockTopRatedTVSeriesBloc
    extends MockBloc<TVSeriesListEvent, TVSeriesListState>
    implements TopRatedTVSeriesBloc {}

class MockWatchlistTVSeriesBloc
    extends MockBloc<TVSeriesListEvent, TVSeriesListState>
    implements WatchlistTVSeriesBloc {}

class MockTVSeriesRecommendationsBloc
    extends MockBloc<TVSeriesListEvent, TVSeriesListState>
    implements TVSeriesRecommendationsBloc {}

class MockSearchTVSeriesBloc
    extends MockBloc<SearchTVSeriesEvent, TVSeriesListState>
    implements SearchTVSeriesBloc {}

class MockTVSeriesDetailBloc
    extends MockBloc<TVSeriesDetailEvent, TVSeriesDetailState>
    implements TVSeriesDetailBloc {}

class MockTVSeasonBloc extends MockBloc<TVSeasonEvent, TVSeasonState>
    implements TVSeasonBloc {}

class MockTVSeriesWatchlistStatusBloc
    extends MockBloc<TVSeriesWatchlistStatusEvent, TVSeriesWatchlistStatusState>
    implements TVSeriesWatchlistStatusBloc {}

/// Wraps [page] in a [MaterialApp] whose unknown routes render their name,
/// so tests can assert navigation.
Widget testApp({
  required Widget page,
  required List<BlocProvider> providers,
  List<NavigatorObserver> observers = const [],
}) {
  return MultiBlocProvider(
    providers: providers,
    child: MaterialApp(
      home: page,
      navigatorObservers: observers,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        builder: (_) => Scaffold(body: Text('route:${settings.name}')),
      ),
    ),
  );
}

void expectRoute(String route) {
  expect(find.text('route:$route'), findsOneWidget);
}

/// Advances past route transitions without waiting for endless animations
/// such as image loading spinners.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}
