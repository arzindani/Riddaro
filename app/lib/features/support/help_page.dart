import 'package:material_ui/material_ui.dart';

import '../../legal.dart';
import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help and support'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(RiddaroSpacing.lg),
        children: [
          const RiddaroPageHeader(
            title: 'Need a hand?',
            subtitle: 'Quick answers and account information.',
          ),
          const SizedBox(height: RiddaroSpacing.lg),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: const ListTile(
              leading: Icon(Icons.help_outline_rounded),
              title: Text('How do I play?'),
              subtitle: Text(
                'Open a game from Play and use its on-screen instructions.',
              ),
            ),
          ),
          const SizedBox(height: RiddaroSpacing.sm),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: const ListTile(
              leading: Icon(Icons.cloud_outlined),
              title: Text('Will my progress sync?'),
              subtitle: Text(
                'Progress syncs after you create or link an account.',
              ),
            ),
          ),
          const SizedBox(height: RiddaroSpacing.sm),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const LegalDocumentPage(document: LegalDocument.privacy),
                ),
              ),
            ),
          ),
          const SizedBox(height: RiddaroSpacing.sm),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Terms'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const LegalDocumentPage(document: LegalDocument.terms),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
