import 'package:material_ui/material_ui.dart';

import '../games/gridset/gridset_game.dart';

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Archive'),
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.grid_on_rounded),
              title: const Text('Gridset'),
              subtitle: const Text('Daily puzzles with date-based history'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const GridsetGamePage(initialArchiveMode: true),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
