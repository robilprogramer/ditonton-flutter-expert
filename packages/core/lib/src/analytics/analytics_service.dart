import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/widgets.dart';

/// App-wide analytics & crash reporting contract.
///
/// Feature modules depend on this abstraction instead of Firebase directly,
/// which keeps them testable and lets the app run without a Firebase project
/// (see [NoopAnalyticsService]).
abstract class AnalyticsService {
  List<NavigatorObserver> get navigatorObservers;

  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  });

  /// Forces a crash to verify the Crashlytics integration.
  void testCrash();
}

/// Used when Firebase is not configured (e.g. `google-services.json` is
/// missing) and in tests.
class NoopAnalyticsService implements AnalyticsService {
  const NoopAnalyticsService();

  @override
  List<NavigatorObserver> get navigatorObservers => const [];

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  }) async {}

  @override
  void testCrash() {}
}

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService({
    required FirebaseAnalytics analytics,
    required FirebaseCrashlytics crashlytics,
  }) : _analytics = analytics,
       _crashlytics = crashlytics;

  final FirebaseAnalytics _analytics;
  final FirebaseCrashlytics _crashlytics;

  @override
  List<NavigatorObserver> get navigatorObservers => [
    FirebaseAnalyticsObserver(analytics: _analytics),
  ];

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) {
    return _analytics.logEvent(name: name, parameters: parameters);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    bool fatal = false,
  }) {
    return _crashlytics.recordError(error, stackTrace, fatal: fatal);
  }

  @override
  void testCrash() => _crashlytics.crash();
}
