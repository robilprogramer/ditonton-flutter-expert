import 'package:core/core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase and routes uncaught errors to Crashlytics.
///
/// Firebase reads its configuration from `android/app/google-services.json`.
/// When that file is missing (e.g. a fresh clone without a Firebase project),
/// the app keeps working with a [NoopAnalyticsService].
Future<AnalyticsService> initializeFirebase() async {
  try {
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint('Firebase is not configured, analytics disabled: $error');
    return const NoopAnalyticsService();
  }

  final crashlytics = FirebaseCrashlytics.instance;
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };

  final analytics = FirebaseAnalytics.instance;
  await analytics.logAppOpen();
  return FirebaseAnalyticsService(
    analytics: analytics,
    crashlytics: crashlytics,
  );
}
