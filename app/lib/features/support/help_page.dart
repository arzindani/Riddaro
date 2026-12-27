import 'package:material_ui/material_ui.dart';

import '../../legal.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help and support'),
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const ListTile(
            leading: Icon(Icons.help_outline_rounded),
            title: Text('How do I play?'),
            subtitle: Text(
              'Open a game from Play and use its on-screen instructions.',
            ),
          ),
          const ListTile(
            leading: Icon(Icons.cloud_outlined),
            title: Text('Will my progress sync?'),
            subtitle: Text(
              'Progress syncs after you create or link an account.',
            ),
          ),
          ListTile(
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
          ListTile(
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
        ],
      ),
    );
  }
}
