import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'legal.dart';

class AppTelemetry {
  AppTelemetry._();

  static bool _crashReportingEnabled = false;
  static const allowedEventNames = {
    'game_selected',
    'game_started',
    'game_finished',
    'preference_changed',
    'ranking_submitted',
    'achievement_unlocked',
    'archive_opened',
    'app_error',
  };
  static const allowedParameterNames = {
    'game_id',
    'difficulty',
    'achievement_id',
    'surface',
    'preference',
    'value',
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
    if (!kIsWeb) {
      try {
        await crashlytics.setCrashlyticsCollectionEnabled(
          crashReportingEnabled,
        );
      } catch (_) {
        _crashReportingEnabled = false;
      }
    } else {
      _crashReportingEnabled = false;
    }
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

  static Future<void> rankingSubmitted(String game, String difficulty) async {
    await _logEvent('ranking_submitted', {
      'game_id': game,
      'difficulty': difficulty,
    });
  }

  static Future<void> achievementUnlocked(String achievementId) async {
    await _logEvent('achievement_unlocked', {'achievement_id': achievementId});
  }

  static Future<void> archiveOpened(String gameId) async {
    await _logEvent('archive_opened', {'game_id': gameId});
  }

  static Future<void> errorReported(String surface) async {
    await _logEvent('app_error', {'surface': surface});
  }

  static Future<void> _logEvent(
    String name,
    Map<String, Object> parameters,
  ) async {
    if (Firebase.apps.isEmpty) return;
    if (!allowedEventNames.contains(name)) return;
    if (parameters.keys.any(
      (parameter) => !allowedParameterNames.contains(parameter),
    )) {
      return;
    }
    if (!await ConsentPreferences.analyticsEnabled()) return;
    await analytics.logEvent(name: name, parameters: parameters);
  }
}
