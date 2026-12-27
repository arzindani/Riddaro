import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool haptics = true;
  bool sound = false;
  bool reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      haptics = preferences.getBool('preference_haptics') ?? true;
      sound = preferences.getBool('preference_sound') ?? false;
      reducedMotion = preferences.getBool('preference_reduced_motion') ?? false;
    });
  }

  Future<void> _save(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('preference_$key', value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Haptic feedback'),
            subtitle: const Text('Vibrate for supported actions'),
            value: haptics,
            onChanged: (value) {
              setState(() => haptics = value);
              _save('haptics', value);
            },
          ),
          SwitchListTile(
            title: const Text('Sound effects'),
            subtitle: const Text('Play game and interface sounds'),
            value: sound,
            onChanged: (value) {
              setState(() => sound = value);
              _save('sound', value);
            },
          ),
          SwitchListTile(
            title: const Text('Reduce motion'),
            subtitle: const Text('Minimize animations and movement'),
            value: reducedMotion,
            onChanged: (value) {
              setState(() => reducedMotion = value);
              _save('reduced_motion', value);
            },
          ),
        ],
      ),
    );
  }
}
