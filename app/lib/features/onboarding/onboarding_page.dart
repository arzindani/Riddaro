import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});
  static const completedPreferenceKey = 'onboarding_completed';
  static final completedNotifier = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome'),
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const Text(
              'A little challenge every day',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text(
              'Choose a game, complete challenges, save progress, and climb the rankings.',
            ),
            const Spacer(),
            FilledButton(
              onPressed: () async {
                final preferences = await SharedPreferences.getInstance();
                await preferences.setBool(completedPreferenceKey, true);
                completedNotifier.value = true;
                if (context.mounted) {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              },
              child: const Text('Start playing'),
            ),
          ],
        ),
      ),
    );
  }
}
