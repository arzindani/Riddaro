import 'dart:math';

class RiddaroEconomyState {
  RiddaroEconomyState({
    this.coins = 0,
    this.gems = 0,
    this.streak = 0,
    this.lastRewardDate,
  });

  int coins;
  int gems;
  int streak;
  String? lastRewardDate;
}

class RiddaroDailyReward {
  const RiddaroDailyReward({
    required this.claimed,
    required this.coins,
    required this.gems,
    required this.streak,
    required this.gemChance,
  });

  final bool claimed;
  final int coins;
  final int gems;
  final int streak;
  final double gemChance;
}

class RiddaroEconomy {
  static String utcDateKey(DateTime date) =>
      date.toUtc().toIso8601String().substring(0, 10);

  static RiddaroDailyReward claimDaily(
    RiddaroEconomyState state,
    DateTime now,
    Random random,
  ) {
    final today = utcDateKey(now);
    if (state.lastRewardDate == today) {
      return RiddaroDailyReward(
        claimed: false,
        coins: 0,
        gems: 0,
        streak: state.streak,
        gemChance: 0,
      );
    }
    final previous = state.lastRewardDate == null
        ? null
        : DateTime.parse('${state.lastRewardDate}T00:00:00Z');
    final streak =
        previous != null &&
            DateTime.parse('${today}T00:00:00Z').difference(previous).inDays ==
                1
        ? state.streak + 1
        : 1;
    final coins = 100 + (streak - 1) * 25;
    final gemChance = min(0.30, 0.15 + (streak - 1) * 0.03);
    final gems = random.nextDouble() < gemChance ? 1 + (streak - 1) ~/ 7 : 0;
    state.coins += coins;
    state.gems += gems;
    state.streak = streak;
    state.lastRewardDate = today;
    return RiddaroDailyReward(
      claimed: true,
      coins: coins,
      gems: gems,
      streak: streak,
      gemChance: gemChance,
    );
  }
}
