import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';
import '../../asset_registry.dart';
import 'achievement_service.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  int snakeRuns = 0;
  int snakeBest = 0;
  int gridsetCompleted = 0;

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
    if (!mounted) return;
    var progress = AchievementProgress(
      snakeRuns: preferences.getInt('snake_runs_played') ?? 0,
      snakeBest:
          preferences.getInt('snake_best_score_hard') ??
          preferences.getInt('snake_best_score_medium') ??
          preferences.getInt('snake_best_score_easy') ??
          0,
      gridsetCompleted: completed,
    );
    await progress.persist();
    final cloudProgress = await AchievementProgress.loadCloudProgress();
    if (cloudProgress != null) progress = cloudProgress;
    if (!mounted) return;
    setState(() {
      snakeRuns = progress.snakeRuns;
      snakeBest = progress.snakeBest;
      gridsetCompleted = progress.gridsetCompleted;
    });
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
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(RiddaroSpacing.lg),
        children: [
          const RiddaroPageHeader(
            title: 'Your milestones',
            subtitle:
                'Progress is saved to your account with a local fallback.',
          ),
          const SizedBox(height: RiddaroSpacing.lg),
          _achievement(
            title: 'First run',
            subtitle: 'Complete one Snake run',
            earned: snakeRuns >= 1,
            progress: '${snakeRuns.clamp(0, 1)} / 1',
            asset: AppAssets.achievementFirstRun,
          ),
          _achievement(
            title: 'Snake sprinter',
            subtitle: 'Score 25 or more in Snake',
            earned: snakeBest >= 25,
            progress: '$snakeBest / 25',
            asset: AppAssets.achievementStreak,
          ),
          _achievement(
            title: 'Puzzle solver',
            subtitle: 'Complete one Gridset puzzle',
            earned: gridsetCompleted >= 1,
            progress: '${gridsetCompleted.clamp(0, 1)} / 1',
            asset: AppAssets.achievementGridset,
          ),
          _achievement(
            title: 'Cross-game explorer',
            subtitle: 'Play Snake and complete a Gridset puzzle',
            earned: snakeRuns > 0 && gridsetCompleted > 0,
            progress:
                '${((snakeRuns > 0 ? 1 : 0) + (gridsetCompleted > 0 ? 1 : 0)).clamp(0, 2)} / 2',
            asset: AppAssets.achievementArcade,
          ),
        ],
      ),
    );
  }
}
