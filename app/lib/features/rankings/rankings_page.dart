import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';
import '../../asset_registry.dart';
import '../../telemetry.dart';

class RankingsPage extends StatefulWidget {
  const RankingsPage({super.key});

  @override
  State<RankingsPage> createState() => _RankingsPageState();
}

class _RankingsPageState extends State<RankingsPage> {
  String difficulty = 'medium';
  bool loading = true;
  List<Map<String, dynamic>> entries = [];
  String? message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await AppTelemetry.rankingViewed('snake', difficulty);
    if (Firebase.apps.isEmpty) {
      if (mounted) setState(() => loading = false);
      return;
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('leaderboards')
          .doc('snake')
          .collection(difficulty)
          .doc('scores')
          .collection('entries')
          .orderBy('score', descending: true)
          .limit(20)
          .get();
      if (mounted) {
        setState(() {
          entries = snapshot.docs.map((document) => document.data()).toList();
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          message = 'Could not load rankings.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rankings'),
        backgroundColor: RiddaroColors.paper,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              RiddaroSpacing.lg,
              RiddaroSpacing.lg,
              RiddaroSpacing.lg,
              RiddaroSpacing.sm,
            ),
            child: RiddaroPageHeader(
              title: 'Leaderboard',
              subtitle: 'Snake run scores by difficulty.',
            ),
          ),
          const SizedBox(height: RiddaroSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: RiddaroSpacing.lg),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'easy', label: Text('Easy')),
                ButtonSegment(value: 'medium', label: Text('Medium')),
                ButtonSegment(value: 'hard', label: Text('Hard')),
              ],
              selected: {difficulty},
              onSelectionChanged: (value) {
                setState(() {
                  difficulty = value.first;
                  loading = true;
                  entries = [];
                });
                _load();
              },
            ),
          ),
          const SizedBox(height: RiddaroSpacing.md),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : message != null
                ? Center(child: Text(message!))
                : entries.isEmpty
                ? Center(
                    child: RiddaroCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            AppAssets.rankingsEmpty,
                            width: 180,
                            height: 180,
                          ),
                          const Text(
                            'Rankings are available after you complete scored games.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: RiddaroSpacing.lg,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: RiddaroSpacing.sm,
                        ),
                        child: RiddaroCard(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: RiddaroColors.tealLight,
                              foregroundColor: RiddaroColors.tealDark,
                              child: Text('${index + 1}'),
                            ),
                            title: Text(
                              entry['displayName'] is String &&
                                      (entry['displayName'] as String)
                                          .isNotEmpty
                                  ? '${entry['displayName']} — ${entry['score'] ?? 0}'
                                  : 'Score ${entry['score'] ?? 0}',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
