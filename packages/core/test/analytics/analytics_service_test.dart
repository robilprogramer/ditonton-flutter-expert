import 'package:core/core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAnalytics extends Mock implements FirebaseAnalytics {}

class MockFirebaseCrashlytics extends Mock implements FirebaseCrashlytics {}

void main() {
  group('FirebaseAnalyticsService', () {
    late MockFirebaseAnalytics analytics;
    late MockFirebaseCrashlytics crashlytics;
    late FirebaseAnalyticsService service;

    setUp(() {
      analytics = MockFirebaseAnalytics();
      crashlytics = MockFirebaseCrashlytics();
      service = FirebaseAnalyticsService(
        analytics: analytics,
        crashlytics: crashlytics,
      );
    });

    test('logs events to Firebase Analytics', () async {
      when(
        () => analytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer((_) async {});

      await service.logEvent('add_to_watchlist', parameters: {'item_id': 1});

      verify(
        () => analytics.logEvent(
          name: 'add_to_watchlist',
          parameters: {'item_id': 1},
        ),
      ).called(1);
    });

    test('records errors to Crashlytics', () async {
      final error = Exception('boom');
      final stack = StackTrace.current;
      when(
        () => crashlytics.recordError(error, stack, fatal: true),
      ).thenAnswer((_) async {});

      await service.recordError(error, stack, fatal: true);

      verify(
        () => crashlytics.recordError(error, stack, fatal: true),
      ).called(1);
    });

    test('forces a test crash through Crashlytics', () {
      service.testCrash();

      verify(() => crashlytics.crash()).called(1);
    });

    test('provides an analytics navigator observer', () {
      expect(
        service.navigatorObservers.single,
        isA<FirebaseAnalyticsObserver>(),
      );
    });
  });

  group('NoopAnalyticsService', () {
    const service = NoopAnalyticsService();

    test('does nothing and has no observers', () async {
      await service.logEvent('event');
      await service.recordError(Exception(), null);
      service.testCrash();

      expect(service.navigatorObservers, isEmpty);
    });
  });
}
