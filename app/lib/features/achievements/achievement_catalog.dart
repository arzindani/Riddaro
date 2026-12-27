class AchievementProgress {
  const AchievementProgress({
    required this.snakeRuns,
    required this.snakeBest,
    required this.gridsetCompleted,
    required this.gamesPlayed,
  });

  final int snakeRuns;
  final int snakeBest;
  final int gridsetCompleted;
  final int gamesPlayed;
}

class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.target,
    required this.current,
  });

  final String id;
  final String title;
  final String subtitle;
  final String asset;
  final int target;
  final int Function(AchievementProgress progress) current;

  bool isEarned(AchievementProgress progress) => current(progress) >= target;

  int progressValue(AchievementProgress progress) =>
      current(progress).clamp(0, target);

  String progressText(AchievementProgress progress) =>
      '${progressValue(progress)} / $target';
}

class AchievementCatalog {
  static const definitions = <AchievementDefinition>[
    AchievementDefinition(
      id: 'first-run',
      title: 'First run',
      subtitle: 'Complete one Snake run',
      asset: 'assets/achievements/first-run.png',
      target: 1,
      current: _snakeRuns,
    ),
    AchievementDefinition(
      id: 'snake-sprinter',
      title: 'Snake sprinter',
      subtitle: 'Score 25 or more in Snake',
      asset: 'assets/achievements/streak.png',
      target: 25,
      current: _snakeBest,
    ),
    AchievementDefinition(
      id: 'puzzle-solver',
      title: 'Puzzle solver',
      subtitle: 'Complete one Gridset puzzle',
      asset: 'assets/achievements/gridset-solver.png',
      target: 1,
      current: _gridsetCompleted,
    ),
    AchievementDefinition(
      id: 'explorer',
      title: 'Explorer',
      subtitle: 'Try three different games',
      asset: 'assets/achievements/explorer.png',
      target: 3,
      current: _gamesPlayed,
    ),
    AchievementDefinition(
      id: 'high-score',
      title: 'High score',
      subtitle: 'Reach 100 points in one game',
      asset: 'assets/achievements/star.png',
      target: 100,
      current: _snakeBest,
    ),
    AchievementDefinition(
      id: 'arcade-ready',
      title: 'Arcade ready',
      subtitle: 'Complete 10 scored runs',
      asset: 'assets/achievements/arcade.png',
      target: 10,
      current: _snakeRuns,
    ),
  ];

  static int _snakeRuns(AchievementProgress progress) => progress.snakeRuns;
  static int _snakeBest(AchievementProgress progress) => progress.snakeBest;
  static int _gridsetCompleted(AchievementProgress progress) =>
      progress.gridsetCompleted;
  static int _gamesPlayed(AchievementProgress progress) => progress.gamesPlayed;
}
