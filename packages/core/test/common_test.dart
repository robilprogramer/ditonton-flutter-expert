import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('failures', () {
    test('are equal when type and message match', () {
      expect(const ServerFailure('a'), const ServerFailure('a'));
      expect(const ConnectionFailure('a').props, ['a']);
      expect(const DatabaseFailure('a').message, 'a');
      expect(const SSLFailure('a'), isNot(const ServerFailure('a')));
    });
  });

  test('failures and views can be created at runtime', () {
    // Runtime (non-const) construction keeps constructors in coverage.
    // ignore_for_file: prefer_const_constructors
    final failures = <Failure>[
      ServerFailure('a'),
      ConnectionFailure('a'),
      DatabaseFailure('a'),
      SSLFailure('a'),
    ];
    expect(failures.map((f) => f.message).toSet(), {'a'});
    expect(LoadingView(key: const Key('loading')).key, const Key('loading'));
  });

  test('DatabaseException keeps its message', () {
    expect(DatabaseException('disk').message, 'disk');
    expect(ServerException(), isA<Exception>());
  });

  group('GenreModel', () {
    const model = GenreModel(id: 1, name: 'Action');

    test('parses and serialises JSON', () {
      expect(GenreModel.fromJson(const {'id': 1, 'name': 'Action'}), model);
      expect(model.toJson(), {'id': 1, 'name': 'Action'});
    });

    test('maps to the Genre entity', () {
      expect(model.toEntity(), const Genre(id: 1, name: 'Action'));
      expect(model.toEntity().props, [1, 'Action']);
    });
  });

  testWidgets('theme uses the Ditonton colours', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: appTheme, home: const Text('Ditonton')),
    );

    expect(appTheme.colorScheme.primary, mikadoYellow);
    expect(appTheme.scaffoldBackgroundColor, richBlack);
  });

  test('routeObserver observes modal routes', () {
    expect(routeObserver, isA<RouteObserver<ModalRoute<void>>>());
  });

  group('request state views', () {
    testWidgets('LoadingView shows a progress indicator', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoadingView()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('MessageView shows a message without retry', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: MessageView(message: 'Empty')),
      );

      expect(find.text('Empty'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('MessageView retry button calls back', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: MessageView(message: 'Error', onRetry: () => retried = true),
        ),
      );

      await tester.tap(find.text('Retry'));

      expect(retried, isTrue);
    });
  });
}
