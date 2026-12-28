import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'legal_content.dart';

void main() => runApp(const RiddaroWebsite());

class RiddaroWebsite extends StatelessWidget {
  const RiddaroWebsite({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riddaro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F2E8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF356B64),
          surface: const Color(0xFFF7F2E8),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF101715),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF82BFB3),
          brightness: Brightness.dark,
          surface: const Color(0xFF101715),
        ),
      ),
      themeMode: ThemeMode.system,
      home: const LandingPage(),
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  static const consentPreferenceKey = 'website_storage_notice_seen';
  bool _showConsentNotice = false;
  bool _consentLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadConsentNotice();
  }

  Future<void> _loadConsentNotice() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _showConsentNotice =
          !(preferences.getBool(consentPreferenceKey) ?? false);
      _consentLoaded = true;
    });
  }

  Future<void> _dismissConsentNotice() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(consentPreferenceKey, true);
    if (!mounted) return;
    setState(() => _showConsentNotice = false);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 760;
    final theme = Theme.of(context);
    final headingColor = theme.colorScheme.onSurface;
    final bodyColor = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 20 : 48,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          _BrandMark(),
                          SizedBox(width: 12),
                          Text(
                            'RIDDARO',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: compact ? 64 : 110),
                      Text(
                        'Small games.\nBright ideas.',
                        style: TextStyle(
                          color: headingColor,
                          fontSize: compact ? 54 : 88,
                          height: 0.95,
                          fontWeight: FontWeight.w800,
                          letterSpacing: compact ? -3 : -5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: 540,
                        child: Text(
                          'A calm collection of word, logic, and number games made for a few satisfying minutes each day.',
                          style: TextStyle(
                            color: bodyColor,
                            fontSize: 20,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 34),
                      FilledButton(
                        onPressed: () {},
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF17202A),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(190, 54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Coming soon',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      SizedBox(height: compact ? 64 : 100),
                      Text(
                        'Riddaro is made by Gilded Axis.',
                        style: TextStyle(
                          color: bodyColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 18,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const _WebLegalPage(
                                  title: 'Privacy Policy',
                                  route: riddaroPrivacyLink,
                                ),
                              ),
                            ),
                            child: const Text('Privacy Policy'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const _WebLegalPage(
                                  title: 'Terms of Service',
                                  route: riddaroTermsLink,
                                ),
                              ),
                            ),
                            child: const Text('Terms of Service'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_consentLoaded && _showConsentNotice)
            Positioned(
              left: compact ? 12 : 24,
              right: compact ? 12 : 24,
              bottom: 16,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(16),
                    color: const Color(0xFF17202A),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'This website uses essential local storage only. Optional analytics and advertising cookies are not enabled.',
                              style: TextStyle(
                                color: Colors.white,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed: _dismissConsentNotice,
                            child: const Text(
                              'Got it',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WebLegalPage extends StatelessWidget {
  const _WebLegalPage({required this.title, required this.route});

  final String title;
  final String route;

  @override
  Widget build(BuildContext context) {
    final privacy = route == riddaroPrivacyLink;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SelectableText(
              privacy
                  ? 'Riddaro collects account, gameplay, device, usage, diagnostic, and communication data as described in the Privacy Policy page. Optional analytics and crash reporting are off by default. Account and local progress deletion is available from Riddaro account settings.'
                  : 'Riddaro is provided under the Terms of Service. Users must follow acceptable-use rules, may not abuse rankings or security, retain responsibility for account credentials, and grant Riddaro the limited rights described for submitted content.',
              style: TextStyle(
                height: 1.55,
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF356B64),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Icon(Icons.extension_rounded, color: Colors.white),
    );
  }
}
