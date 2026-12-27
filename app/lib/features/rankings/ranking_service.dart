import 'package:cloud_functions/cloud_functions.dart';

import '../../telemetry.dart';

class RankingService {
  const RankingService._();

  static Future<void> submit({
    required String game,
    required String difficulty,
    required int score,
    int? elapsedSeconds,
    int? hintsUsed,
    String? dailyKey,
  }) async {
    final payload = <String, Object>{
      'game': game,
      'difficulty': difficulty,
      'score': score,
    };
    if (elapsedSeconds != null) payload['elapsedSeconds'] = elapsedSeconds;
    if (hintsUsed != null) payload['hintsUsed'] = hintsUsed;
    if (dailyKey != null) payload['dailyKey'] = dailyKey;
    await FirebaseFunctions.instance
        .httpsCallable('submitScore')
        .call<void>(payload);
    await AppTelemetry.rankingSubmitted(game, score);
  }
}
