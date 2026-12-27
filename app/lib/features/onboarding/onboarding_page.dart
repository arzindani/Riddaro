import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});
  static const completedPreferenceKey = 'onboarding_completed';
  static final completedNotifier = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(RiddaroSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              RiddaroCard(
                padding: const EdgeInsets.all(RiddaroSpacing.xl),
                color: RiddaroColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: RiddaroColors.teal,
                        borderRadius: BorderRadius.circular(
                          RiddaroRadii.medium,
                        ),
                      ),
                      child: const Icon(
                        Icons.extension_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: RiddaroSpacing.lg),
                    Text(
                      'A little challenge every day',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: RiddaroSpacing.sm),
                    Text(
                      'Choose a game, complete challenges, save progress, and climb the rankings.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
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
      ),
    );
  }
}
