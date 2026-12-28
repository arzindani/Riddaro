import 'package:material_ui/material_ui.dart';

import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';
import '../../asset_registry.dart';
import '../games/gridset/gridset_game.dart';

class ArchivePage extends StatelessWidget {
  const ArchivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Archive'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(RiddaroSpacing.lg),
        children: [
          const RiddaroPageHeader(
            title: 'Daily history',
            subtitle: 'Pick a puzzle with a repeatable historical result.',
          ),
          const SizedBox(height: RiddaroSpacing.lg),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: RiddaroSpacing.lg,
                vertical: RiddaroSpacing.md,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: RiddaroColors.tealLight,
                  borderRadius: BorderRadius.circular(RiddaroRadii.medium),
                ),
                child: Image.asset(AppAssets.archiveEmpty, fit: BoxFit.cover),
              ),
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
