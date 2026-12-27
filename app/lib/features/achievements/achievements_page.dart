import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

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
    setState(() {
      snakeRuns = preferences.getInt('snake_runs_played') ?? 0;
      snakeBest =
          preferences.getInt('snake_best_score_hard') ??
          preferences.getInt('snake_best_score_medium') ??
          preferences.getInt('snake_best_score_easy') ??
          0;
      gridsetCompleted = completed;
    });
  }

  Widget _achievement({
    required String title,
    required String subtitle,
    required bool earned,
    required String progress,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(
          earned ? Icons.emoji_events : Icons.emoji_events_outlined,
          color: earned ? const Color(0xFFB87924) : null,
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
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _achievement(
            title: 'First run',
            subtitle: 'Complete one Snake run',
            earned: snakeRuns >= 1,
            progress: '${snakeRuns.clamp(0, 1)} / 1',
          ),
          _achievement(
            title: 'Snake sprinter',
            subtitle: 'Score 25 or more in Snake',
            earned: snakeBest >= 25,
            progress: '$snakeBest / 25',
          ),
          _achievement(
            title: 'Puzzle solver',
            subtitle: 'Complete one Gridset puzzle',
            earned: gridsetCompleted >= 1,
            progress: '${gridsetCompleted.clamp(0, 1)} / 1',
          ),
        ],
      ),
    );
  }
}
