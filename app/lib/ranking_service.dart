import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'telemetry.dart';

class RankingService {
  RankingService._();

  static Future<void> submitScore({
    required String game,
    required String difficulty,
    required int score,
    String? dailyKey,
  }) async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous || score <= 0) return;

    final parameters = <String, Object>{
      'game': game,
      'difficulty': difficulty,
      'score': score,
    };
    if (dailyKey != null) parameters['dailyKey'] = dailyKey;
    await FirebaseFunctions.instance
        .httpsCallable('submitScore')
        .call<void>(parameters);
    await AppTelemetry.rankingSubmitted(game, difficulty);
  }
}
