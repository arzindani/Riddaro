import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'legal.dart';

class AppTelemetry {
  AppTelemetry._();

  static bool _crashReportingEnabled = false;

  static final analytics = FirebaseAnalytics.instance;
  static final crashlytics = FirebaseCrashlytics.instance;

  static Future<void> applyConsent() async {
    if (Firebase.apps.isEmpty) return;
    final analyticsEnabled = await ConsentPreferences.analyticsEnabled();
    final crashReportingEnabled =
        await ConsentPreferences.crashReportingEnabled();
    _crashReportingEnabled = crashReportingEnabled;
    await analytics.setAnalyticsCollectionEnabled(analyticsEnabled);
    await crashlytics.setCrashlyticsCollectionEnabled(crashReportingEnabled);
  }

  static void installErrorHandlers() {
    if (Firebase.apps.isEmpty) return;
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      if (_crashReportingEnabled) {
        crashlytics.recordFlutterFatalError(details);
      }
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      if (_crashReportingEnabled) {
        crashlytics.recordError(error, stack, fatal: true);
      }
      return true;
    };
  }

  static Future<void> gameSelected(String gameId) async {
    await _logEvent('game_selected', {'game_id': gameId});
  }

  static Future<void> gameStarted(
    String gameId,
    Map<String, Object> details,
  ) async {
    await _logEvent('game_started', {'game_id': gameId, ...details});
  }

  static Future<void> gameFinished(
    String gameId,
    Map<String, Object> details,
  ) async {
    await _logEvent('game_finished', {'game_id': gameId, ...details});
  }

  static Future<void> preferenceChanged(String preference, Object value) async {
    await _logEvent('preference_changed', {
      'preference': preference,
      'value': value.toString(),
    });
  }

  static Future<void> _logEvent(
    String name,
    Map<String, Object> parameters,
  ) async {
    if (Firebase.apps.isEmpty) return;
    if (!await ConsentPreferences.analyticsEnabled()) return;
    await analytics.logEvent(name: name, parameters: parameters);
  }
}
