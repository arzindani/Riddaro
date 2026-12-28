import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../guest_session.dart';
import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class SettingsPreferences {
  static final reducedMotionNotifier = ValueNotifier<bool>(false);
  static final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
  static const themeModePreferenceKey = 'preference_theme_mode';

  static ThemeMode themeModeFromName(String? name) {
    switch (name) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String themeModeName(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}

class _SettingsPageState extends State<SettingsPage> {
  bool haptics = true;
  bool sound = false;
  bool reducedMotion = false;
  ThemeMode themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final account = await GuestSession.instance.loadPreferences();
    if (!mounted) return;
    setState(() {
      haptics =
          account['haptics'] as bool? ??
          preferences.getBool('preference_haptics') ??
          true;
      sound =
          account['sound'] as bool? ??
          preferences.getBool('preference_sound') ??
          false;
      reducedMotion =
          account['reduced_motion'] as bool? ??
          preferences.getBool('preference_reduced_motion') ??
          false;
      themeMode = SettingsPreferences.themeModeFromName(
        preferences.getString(SettingsPreferences.themeModePreferenceKey),
      );
    });
    SettingsPreferences.reducedMotionNotifier.value = reducedMotion;
    SettingsPreferences.themeModeNotifier.value = themeMode;
  }

  Future<void> _saveThemeMode(ThemeMode value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      SettingsPreferences.themeModePreferenceKey,
      SettingsPreferences.themeModeName(value),
    );
    if (!mounted) return;
    setState(() => themeMode = value);
    SettingsPreferences.themeModeNotifier.value = value;
  }

  Future<void> _save(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('preference_$key', value);
    if (key == 'haptics') {
      await preferences.setBool('snake_haptics_enabled', value);
    } else if (key == 'sound') {
      await preferences.setBool('snake_sound_enabled', value);
    } else if (key == 'reduced_motion') {
      SettingsPreferences.reducedMotionNotifier.value = value;
    }
    await GuestSession.instance.savePreference(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(RiddaroSpacing.lg),
        children: [
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text('Haptic feedback'),
              subtitle: const Text('Vibrate for supported actions'),
              value: haptics,
              onChanged: (value) {
                setState(() => haptics = value);
                _save('haptics', value);
              },
            ),
          ),
          const SizedBox(height: RiddaroSpacing.lg),
          RiddaroCard(
            padding: const EdgeInsets.all(RiddaroSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Appearance',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: RiddaroSpacing.sm),
                Text(
                  'Choose how Riddaro looks on this device.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: RiddaroSpacing.sm),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                    ),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selection) {
                    _saveThemeMode(selection.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: RiddaroSpacing.sm),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text('Sound effects'),
              subtitle: const Text('Play game and interface sounds'),
              value: sound,
              onChanged: (value) {
                setState(() => sound = value);
                _save('sound', value);
              },
            ),
          ),
          const SizedBox(height: RiddaroSpacing.sm),
          RiddaroCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              title: const Text('Reduce motion'),
              subtitle: const Text('Minimize animations and movement'),
              value: reducedMotion,
              onChanged: (value) {
                setState(() => reducedMotion = value);
                _save('reduced_motion', value);
              },
            ),
          ),
        ],
      ),
    );
  }
}
