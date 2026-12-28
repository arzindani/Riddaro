import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../telemetry.dart';

class AchievementCatalogEntry {
  const AchievementCatalogEntry({
    required this.id,
    required this.title,
    required this.target,
  });

  final String id;
  final String title;
  final int target;
}

class AchievementProgress {
  const AchievementProgress({
    required this.snakeRuns,
    required this.snakeBest,
    required this.gridsetCompleted,
  });

  final int snakeRuns;
  final int snakeBest;
  final int gridsetCompleted;

  static const catalog = [
    AchievementCatalogEntry(id: 'first_run', title: 'First run', target: 1),
    AchievementCatalogEntry(
      id: 'snake_sprinter',
      title: 'Snake sprinter',
      target: 25,
    ),
    AchievementCatalogEntry(
      id: 'puzzle_solver',
      title: 'Puzzle solver',
      target: 1,
    ),
    AchievementCatalogEntry(
      id: 'cross_game_explorer',
      title: 'Cross-game explorer',
      target: 2,
    ),
  ];

  int progressFor(String id) => switch (id) {
    'first_run' => snakeRuns,
    'snake_sprinter' => snakeBest,
    'puzzle_solver' => gridsetCompleted,
    'cross_game_explorer' =>
      (snakeRuns > 0 ? 1 : 0) + (gridsetCompleted > 0 ? 1 : 0),
    _ => 0,
  };

  bool earned(String id) =>
      progressFor(id) >= (catalog.firstWhere((entry) => entry.id == id).target);

  Future<void> persist() async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return;
    await FirebaseFunctions.instance
        .httpsCallable('syncAchievementProgress')
        .call<void>({
          'snakeRuns': snakeRuns,
          'snakeBest': snakeBest,
          'gridsetCompleted': gridsetCompleted,
        });
    for (final entry in catalog) {
      if (earned(entry.id)) {
        await AppTelemetry.achievementUnlocked(entry.id);
      }
    }
  }

  static Future<AchievementProgress?> loadCloudProgress() async {
    if (Firebase.apps.isEmpty) return null;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return null;
    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('achievements')
          .doc('progress')
          .get();
      final data = document.data();
      if (data == null) return null;
      return AchievementProgress(
        snakeRuns: (data['snakeRuns'] as num?)?.toInt() ?? 0,
        snakeBest: (data['snakeBest'] as num?)?.toInt() ?? 0,
        gridsetCompleted: (data['gridsetCompleted'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }
}
