import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'asset_registry.dart';
import 'features/games/gridset/gridset_game.dart';

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2E8),
      appBar: AppBar(
        title: const Text('Archive'),
        backgroundColor: const Color(0xFFF7F2E8),
        foregroundColor: const Color(0xFF17202A),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              compact ? 20 : 48,
              24,
              compact ? 20 : 48,
              12,
            ),
            sliver: SliverToBoxAdapter(
              child: Material(
                color: const Color(0xFFD2B36B),
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const GridsetGamePage(initialDailyMode: false),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Row(
                      children: [
                        Image.asset(
                          AppAssets.archiveIcon,
                          width: 64,
                          height: 64,
                        ),
                        const SizedBox(width: 18),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Gridset',
                                style: TextStyle(
                                  color: Color(0xFF17202A),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Daily puzzles saved by date',
                                style: TextStyle(color: Color(0xFF17202A)),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Open archive',
                                style: TextStyle(
                                  color: Color(0xFF356B64),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              compact ? 20 : 48,
              18,
              compact ? 20 : 48,
              40,
            ),
            sliver: const SliverToBoxAdapter(
              child: Text(
                'Only puzzles with repeatable historical results are archived. '
                'Action, arcade, and continuous sessions remain in Play.',
                style: TextStyle(color: Color(0xFF65767A)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RankingEntry {
  const RankingEntry({required this.uid, required this.score, this.dailyKey});

  final String uid;
  final int score;
  final String? dailyKey;
}

class RankingsPage extends StatefulWidget {
  const RankingsPage({super.key});

  @override
  State<RankingsPage> createState() => _RankingsPageState();
}

class _RankingsPageState extends State<RankingsPage> {
  String game = 'gridset';
  String scope = 'All time';
  String difficulty = 'medium';

  final difficulties = const {
    'gridset': ['easy', 'medium', 'hard', 'expert'],
    'snake': ['easy', 'normal', 'hard'],
  };

  Future<List<RankingEntry>> _loadScores() async {
    if (Firebase.apps.isEmpty) return const [];
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('leaderboards')
          .doc(game)
          .collection(difficulty)
          .doc('scores')
          .collection('entries')
          .limit(100)
          .get();
      final today = DateTime.now();
      final todayKey =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final entries = snapshot.docs
          .map((document) {
            final data = document.data();
            return RankingEntry(
              uid: data['uid']?.toString() ?? document.id,
              score: (data['score'] as num?)?.toInt() ?? 0,
              dailyKey: data['dailyKey']?.toString(),
            );
          })
          .where((entry) {
            if (scope == 'All time') return true;
            return entry.dailyKey == todayKey;
          })
          .toList();
      entries.sort((a, b) => b.score.compareTo(a.score));
      return entries.take(20).toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    final available = difficulties[game]!;
    if (!available.contains(difficulty)) {
      difficulty = available.first;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F2E8),
      appBar: AppBar(
        title: const Text('Rankings'),
        backgroundColor: const Color(0xFFF7F2E8),
        foregroundColor: const Color(0xFF17202A),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 48),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Gridset'),
                    selected: game == 'gridset',
                    onSelected: (_) => setState(() {
                      game = 'gridset';
                      difficulty = 'medium';
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('Snake'),
                    selected: game == 'snake',
                    onSelected: (_) => setState(() {
                      game = 'snake';
                      difficulty = 'easy';
                    }),
                  ),
                  ChoiceChip(
                    label: const Text('All time'),
                    selected: scope == 'All time',
                    onSelected: (_) => setState(() => scope = 'All time'),
                  ),
                  ChoiceChip(
                    label: const Text('Today'),
                    selected: scope == 'Today',
                    onSelected: (_) => setState(() => scope = 'Today'),
                  ),
                  ...available.map(
                    (value) => ChoiceChip(
                      label: Text(value[0].toUpperCase() + value.substring(1)),
                      selected: difficulty == value,
                      onSelected: (_) => setState(() => difficulty = value),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              compact ? 20 : 48,
              18,
              compact ? 20 : 48,
              40,
            ),
            sliver: SliverToBoxAdapter(
              child: FutureBuilder<List<RankingEntry>>(
                future: _loadScores(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  final entries = snapshot.data ?? const [];
                  if (entries.isEmpty) {
                    return const Card(
                      child: ListTile(
                        leading: Icon(Icons.leaderboard_outlined),
                        title: Text('No rankings yet'),
                        subtitle: Text(
                          'Complete a puzzle or run a score to appear here.',
                        ),
                      ),
                    );
                  }
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: entries.asMap().entries.map((entry) {
                        final rank = entry.key + 1;
                        final item = entry.value;
                        final shortUid = item.uid.length <= 6
                            ? item.uid
                            : item.uid.substring(0, 6);
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: rank == 1
                                ? const Color(0xFFD2B36B)
                                : rank <= 3
                                ? const Color(0xFF6D9F96)
                                : const Color(0xFFE8E1D3),
                            foregroundColor: const Color(0xFF17202A),
                            child: Text('$rank'),
                          ),
                          title: Text('Player $shortUid'),
                          trailing: Text(
                            '${item.score}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
