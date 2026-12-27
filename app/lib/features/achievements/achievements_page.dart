import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';
import 'achievement_catalog.dart';
import '../../guest_session.dart';
import '../../telemetry.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  AchievementProgress progress = const AchievementProgress(
    snakeRuns: 0,
    snakeBest: 0,
    gridsetCompleted: 0,
    gamesPlayed: 0,
  );
  Set<String> cloudUnlocks = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    var completed = 0;
    for (final key in preferences.getKeys()) {
      if (!key.startsWith('gridset_')) continue;
      final value = preferences.getString(key);
      if (value == null) continue;
      try {
        final data = jsonDecode(value) as Map<String, dynamic>;
        if (data['completed'] == true) completed++;
      } catch (_) {}
    }
    final snakeRuns = preferences.getInt('snake_runs_played') ?? 0;
    final snakeBest =
        preferences.getInt('snake_best_score_hard') ??
        preferences.getInt('snake_best_score_medium') ??
        preferences.getInt('snake_best_score_easy') ??
        0;
    final keys = preferences.getKeys();
    final gameIds = <String>{};
    for (final key in keys) {
      if (key.startsWith('progress_gridset') || key.startsWith('gridset_')) {
        gameIds.add('gridset');
      }
      if (key.startsWith('progress_snake') || key.startsWith('snake_')) {
        gameIds.add('snake');
      }
      if (key.startsWith('progress_nova-squadron')) {
        gameIds.add('nova-squadron');
      }
      if (key.startsWith('progress_skystrike') ||
          key.startsWith('skystrike_')) {
        gameIds.add('skystrike');
      }
      if (key.startsWith('progress_skybound')) {
        gameIds.add('skybound');
      }
    }
    final nextProgress = AchievementProgress(
      snakeRuns: snakeRuns,
      snakeBest: snakeBest,
      gridsetCompleted: completed,
      gamesPlayed: gameIds.length,
    );
    if (!mounted) return;
    setState(() {
      progress = nextProgress;
    });
    await GuestSession.instance.syncAchievements(nextProgress);
    for (final achievement in AchievementCatalog.definitions) {
      if (achievement.isEarned(nextProgress) &&
          !cloudUnlocks.contains(achievement.id)) {
        await AppTelemetry.achievementUnlocked(achievement.id);
      }
    }
    final unlocks = await GuestSession.instance.loadAchievementUnlocks();
    if (!mounted) return;
    setState(() => cloudUnlocks = unlocks);
  }

  Widget _achievement({
    required String title,
    required String subtitle,
    required bool earned,
    required String progress,
    required String asset,
  }) {
    return RiddaroCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: RiddaroSpacing.lg,
          vertical: RiddaroSpacing.md,
        ),
        leading: Image.asset(
          asset,
          width: 52,
          height: 52,
          color: earned ? null : const Color(0xFF8F9695),
          colorBlendMode: earned ? null : BlendMode.saturation,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Text(
          progress,
          style: TextStyle(
            color: earned ? const Color(0xFF356B64) : const Color(0xFF6B6B6B),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: RiddaroColors.paper,
      ),
      body: ListView(
        padding: const EdgeInsets.all(RiddaroSpacing.lg),
        children: [
          const RiddaroPageHeader(
            title: 'Your milestones',
            subtitle: 'Progress is saved automatically on this device.',
          ),
          const SizedBox(height: RiddaroSpacing.lg),
          for (final achievement in AchievementCatalog.definitions)
            _achievement(
              title: achievement.title,
              subtitle: achievement.subtitle,
              earned:
                  achievement.isEarned(progress) ||
                  cloudUnlocks.contains(achievement.id),
              progress: achievement.progressText(progress),
              asset: achievement.asset,
            ),
        ],
      ),
    );
  }
}
