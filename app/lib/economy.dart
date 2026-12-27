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
  static String utcDateKey(DateTime date) {
    final utc = date.toUtc();
    return '${utc.year.toString().padLeft(4, '0')}-'
        '${utc.month.toString().padLeft(2, '0')}-'
        '${utc.day.toString().padLeft(2, '0')}';
  }

  static int streakForDates(String? previousDate, String currentDate) {
    if (previousDate == null) return 1;
    final previous = DateTime.parse('${previousDate}T00:00:00Z');
    final current = DateTime.parse('${currentDate}T00:00:00Z');
    final difference = current.difference(previous).inDays;
    return difference == 1 ? 2 : 1;
  }

  static RiddaroDailyReward calculateReward(int streak, Random random) {
    final day = max(1, streak);
    final coins = 100 + (day - 1) * 25;
    final gemChance = min(0.30, 0.15 + (day - 1) * 0.03);
    final gems = random.nextDouble() < gemChance ? 1 + (day - 1) ~/ 7 : 0;
    return RiddaroDailyReward(
      claimed: true,
      coins: coins,
      gems: gems,
      streak: day,
      gemChance: gemChance,
    );
  }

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
    final streak = streakForDates(state.lastRewardDate, today);
    final reward = calculateReward(streak, random);
    state.coins += reward.coins;
    state.gems += reward.gems;
    state.streak = streak;
    state.lastRewardDate = today;
    return RiddaroDailyReward(
      claimed: true,
      coins: reward.coins,
      gems: reward.gems,
      streak: streak,
      gemChance: reward.gemChance,
    );
  }
}

abstract interface class RiddaroPurchaseAdapter {
  Future<List<RiddaroOffer>> getOffers();
  Future<RiddaroPurchaseResult> purchase(String offerId);
  Future<void> restorePurchases();
}

class RiddaroOffer {
  const RiddaroOffer({
    required this.id,
    required this.title,
    required this.gems,
    required this.enabled,
  });

  final String id;
  final String title;
  final int gems;
  final bool enabled;
}

class RiddaroPurchaseResult {
  const RiddaroPurchaseResult({
    required this.success,
    required this.gems,
    required this.message,
  });

  final bool success;
  final int gems;
  final String message;
}

class DisabledRiddaroPurchaseAdapter implements RiddaroPurchaseAdapter {
  @override
  Future<List<RiddaroOffer>> getOffers() async => const [
    RiddaroOffer(id: 'gems-100', title: '100 Gems', gems: 100, enabled: false),
    RiddaroOffer(id: 'gems-500', title: '500 Gems', gems: 500, enabled: false),
    RiddaroOffer(
      id: 'gems-1200',
      title: '1,200 Gems',
      gems: 1200,
      enabled: false,
    ),
  ];

  @override
  Future<RiddaroPurchaseResult> purchase(String offerId) async {
    return RiddaroPurchaseResult(
      success: false,
      gems: 0,
      message: 'Gem purchases are not enabled: $offerId',
    );
  }

  @override
  Future<void> restorePurchases() async {}
}
