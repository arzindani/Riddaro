import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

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
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          SegmentedButton<String>(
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
          const SizedBox(height: 12),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : message != null
                    ? Center(child: Text(message!))
                    : entries.isEmpty
                        ? const Center(
                            child: Text(
                              'Rankings are available after you complete scored games.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: entries.length,
                            itemBuilder: (context, index) {
                              final entry = entries[index];
                              return ListTile(
                                leading: CircleAvatar(child: Text('${index + 1}')),
                                title: Text('Score ${entry['score'] ?? 0}'),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
