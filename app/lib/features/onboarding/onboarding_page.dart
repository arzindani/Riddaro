import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';
import '../../asset_registry.dart';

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
              TweenAnimationBuilder<double>(
                duration: RiddaroMotion.duration,
                tween: Tween(
                  begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.96,
                  end: 1,
                ),
                curve: RiddaroMotion.curve,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: RiddaroCard(
                  padding: const EdgeInsets.all(RiddaroSpacing.xl),
                  color: RiddaroPalette.of(context).surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: RiddaroPalette.of(context).primaryContainer,
                          borderRadius: BorderRadius.circular(
                            RiddaroRadii.medium,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          AppAssets.onboardingHero,
                          fit: BoxFit.cover,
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
