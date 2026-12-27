import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'legal.dart';

class AppTelemetry {
  AppTelemetry._();

  static bool _crashReportingEnabled = false;

  static const allowedEventNames = <String>{
    'game_selected',
    'game_started',
    'game_finished',
    'game_paused',
    'game_restarted',
    'preference_changed',
    'auth_started',
    'auth_completed',
    'auth_failed',
    'ranking_viewed',
    'ranking_submitted',
    'archive_opened',
    'achievement_unlocked',
    'route_opened',
  };

  static const allowedParameters = <String>{
    'game_id',
    'difficulty',
    'mode',
    'score',
    'elapsed_seconds',
    'hints_used',
    'preference',
    'value',
    'provider',
    'result',
    'achievement_id',
  };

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

  static Future<void> gamePaused(String gameId, Object details) async {
    await _logEvent('game_paused', {
      'game_id': gameId,
      'mode': details.toString(),
    });
  }

  static Future<void> gameRestarted(String gameId, String mode) async {
    await _logEvent('game_restarted', {'game_id': gameId, 'mode': mode});
  }

  static Future<void> authStarted(String provider) async {
    await _logEvent('auth_started', {'provider': provider});
  }

  static Future<void> authCompleted(String provider) async {
    await _logEvent('auth_completed', {'provider': provider});
  }

  static Future<void> authFailed(String provider) async {
    await _logEvent('auth_failed', {'provider': provider});
  }

  static Future<void> rankingViewed(String gameId, String difficulty) async {
    await _logEvent('ranking_viewed', {
      'game_id': gameId,
      'difficulty': difficulty,
    });
  }

  static Future<void> rankingSubmitted(String gameId, int score) async {
    await _logEvent('ranking_submitted', {'game_id': gameId, 'score': score});
  }

  static Future<void> archiveOpened(String gameId) async {
    await _logEvent('archive_opened', {'game_id': gameId});
  }

  static Future<void> achievementUnlocked(String achievementId) async {
    await _logEvent('achievement_unlocked', {'achievement_id': achievementId});
  }

  static Future<void> routeOpened(String route) async {
    await _logEvent('route_opened', {'value': route});
  }

  static Future<void> _logEvent(
    String name,
    Map<String, Object> parameters,
  ) async {
    if (Firebase.apps.isEmpty) return;
    if (!await ConsentPreferences.analyticsEnabled()) return;
    if (!allowedEventNames.contains(name)) return;
    final safeParameters = <String, Object>{};
    for (final entry in parameters.entries) {
      if (allowedParameters.contains(entry.key)) {
        safeParameters[entry.key] = entry.value;
      }
    }
    await analytics.logEvent(name: name, parameters: safeParameters);
  }
}
