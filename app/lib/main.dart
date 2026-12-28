import 'dart:math';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'features/games/nova-squadron/nova_squadron.dart';
import 'features/games/duelwing/duelwing.dart';
import 'features/games/fright_flight_clone.dart';
import 'features/games/skybound/flappy_game.dart';
import 'features/games/snake/snake_game.dart';
import 'features/games/gridset/gridset_game.dart';
import 'legal.dart';
import 'guest_session.dart';
import 'features/auth/sign_in_page.dart';
import 'features/profile/profile_page.dart';
import 'features/archive/archive_page.dart';
import 'features/rankings/rankings_page.dart';
import 'features/settings/settings_page.dart';
import 'features/achievements/achievements_page.dart';
import 'features/support/help_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'asset_registry.dart';
import 'design/riddaro_theme.dart';
import 'design/riddaro_components.dart';
import 'economy.dart';
import 'telemetry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // The catalog can still use fallback local entries without Firebase.
  }
  if (Firebase.apps.isNotEmpty) {
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
      if (!kIsWeb) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          false,
        );
      }
    } catch (_) {}
    await AppTelemetry.applyConsent();
    AppTelemetry.installErrorHandlers();
    const googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
    GoogleSignIn.instance
        .initialize(clientId: googleClientId.isEmpty ? null : googleClientId)
        .catchError((_) {});
  }
  runApp(const RiddaroApp());
}

class RiddaroStartupScreen extends StatelessWidget {
  const RiddaroStartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = RiddaroPalette.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reducedMotion ? Duration.zero : RiddaroMotion.duration;

    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          duration: duration,
          tween: Tween(begin: reducedMotion ? 1 : 0.92, end: 1),
          curve: RiddaroMotion.curve,
          builder: (context, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(RiddaroRadii.large),
                  boxShadow: [
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.extension_rounded,
                  size: 38,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: RiddaroSpacing.lg),
              const Text(
                'RIDDARO',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: RiddaroSpacing.lg),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: palette.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RiddaroApp extends StatefulWidget {
  const RiddaroApp({super.key, this.catalogStream});

  final Stream<List<ManagedGame>>? catalogStream;

  @override
  State<RiddaroApp> createState() => _RiddaroAppState();
}

class _RiddaroAppState extends State<RiddaroApp> {
  bool _reducedMotion = false;
  ThemeMode _themeMode = ThemeMode.system;
  RiddaroAccent _accent = RiddaroAccent.teal;
  bool _onboardingComplete = false;
  bool _startupReady = false;
  bool _signedIn = false;
  StreamSubscription<User?>? _authSubscription;
  RiddaroEconomyState _economy = RiddaroEconomyState();
  RiddaroDailyReward? _dailyReward;

  @override
  void initState() {
    super.initState();
    SettingsPreferences.reducedMotionNotifier.addListener(_updateMotion);
    SettingsPreferences.themeModeNotifier.addListener(_updateThemeMode);
    SettingsPreferences.accentNotifier.addListener(_updateAccent);
    OnboardingPage.completedNotifier.addListener(_updateOnboarding);
    _loadMotion();
    _loadThemeMode();
    _loadAccent();
    _loadStartup();
    _loadEconomy();
    if (Firebase.apps.isNotEmpty) {
      _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
        _updateAuthState,
      );
    }
  }

  Future<void> _loadMotion() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getBool('preference_reduced_motion') ?? false;
    if (mounted) {
      setState(() => _reducedMotion = value);
      SettingsPreferences.reducedMotionNotifier.value = value;
    }
  }

  void _updateMotion() {
    if (mounted) {
      setState(
        () => _reducedMotion = SettingsPreferences.reducedMotionNotifier.value,
      );
    }
  }

  Future<void> _loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    final mode = SettingsPreferences.themeModeFromName(
      preferences.getString(SettingsPreferences.themeModePreferenceKey),
    );
    if (!mounted) return;
    setState(() => _themeMode = mode);
    SettingsPreferences.themeModeNotifier.value = mode;
  }

  void _updateThemeMode() {
    if (!mounted) return;
    setState(() => _themeMode = SettingsPreferences.themeModeNotifier.value);
  }

  Future<void> _loadAccent() async {
    final preferences = await SharedPreferences.getInstance();
    final accent = SettingsPreferences.accentFromName(
      preferences.getString(SettingsPreferences.accentPreferenceKey),
    );
    if (!mounted) return;
    setState(() => _accent = accent);
    SettingsPreferences.accentNotifier.value = accent;
  }

  void _updateAccent() {
    if (!mounted) return;
    setState(() => _accent = SettingsPreferences.accentNotifier.value);
  }

  Future<void> _loadStartup() async {
    final preferences = await SharedPreferences.getInstance();
    final onboardingComplete =
        preferences.getBool(OnboardingPage.completedPreferenceKey) ?? false;
    final signedIn = Firebase.apps.isEmpty
        ? true
        : FirebaseAuth.instance.currentUser != null &&
              !FirebaseAuth.instance.currentUser!.isAnonymous;
    if (!mounted) return;
    setState(() {
      _onboardingComplete = onboardingComplete;
      _signedIn = signedIn;
      _startupReady = true;
    });
    OnboardingPage.completedNotifier.value = onboardingComplete;
  }

  void _updateAuthState(User? user) {
    if (!mounted) return;
    setState(() => _signedIn = user != null && !user.isAnonymous);
  }

  Future<void> _loadEconomy() async {
    final data = await GuestSession.instance.loadEconomy();
    if (!mounted) return;
    final economy = RiddaroEconomyState(
      coins: data['coins'] as int? ?? 0,
      gems: data['gems'] as int? ?? 0,
      streak: data['dailyStreak'] as int? ?? 0,
      lastRewardDate: data['lastRewardDate'] as String?,
    );
    final reward = RiddaroEconomy.claimDaily(
      economy,
      DateTime.now(),
      Random.secure(),
    );
    if (reward.claimed) {
      await GuestSession.instance.saveEconomy(
        coins: economy.coins,
        gems: economy.gems,
        dailyStreak: economy.streak,
        lastRewardDate: economy.lastRewardDate,
      );
    }
    if (!mounted) return;
    setState(() {
      _economy = economy;
      _dailyReward = reward.claimed ? reward : null;
    });
  }

  void _updateOnboarding() {
    if (mounted) {
      setState(() {
        _onboardingComplete = OnboardingPage.completedNotifier.value;
      });
    }
  }

  @override
  void dispose() {
    SettingsPreferences.reducedMotionNotifier.removeListener(_updateMotion);
    SettingsPreferences.themeModeNotifier.removeListener(_updateThemeMode);
    SettingsPreferences.accentNotifier.removeListener(_updateAccent);
    OnboardingPage.completedNotifier.removeListener(_updateOnboarding);
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: _reducedMotion),
      child: MaterialApp(
        title: 'Riddaro',
        debugShowCheckedModeBanner: false,
        theme: RiddaroTheme.lightFor(_accent),
        darkTheme: RiddaroTheme.darkFor(_accent),
        themeMode: _themeMode,
        home: !_startupReady
            ? const RiddaroStartupScreen()
            : !_onboardingComplete
            ? const OnboardingPage()
            : !_signedIn
            ? const SignInPage()
            : RiddaroHome(
                catalogStream: widget.catalogStream,
                economy: _economy,
                dailyReward: _dailyReward,
              ),
      ),
    );
  }
}

enum ManagedGameStatus {
  draft,
  internal,
  beta,
  scheduled,
  live,
  paused,
  archived,
}

class ManagedGame {
  const ManagedGame({
    required this.id,
    required this.title,
    required this.status,
    required this.schedule,
    required this.platform,
    required this.minimumAppVersion,
    required this.featured,
    required this.rollout,
    required this.premium,
    this.description = '',
  });

  final String id;
  final String title;
  final ManagedGameStatus status;
  final Map<String, dynamic> schedule;
  final List<String> platform;
  final String minimumAppVersion;
  final bool featured;
  final int rollout;
  final bool premium;
  final String description;

  factory ManagedGame.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const {};
    return ManagedGame.fromMap(snapshot.id, data);
  }

  factory ManagedGame.fromMap(String id, Map<String, dynamic> data) {
    return ManagedGame(
      id: id,
      title: data['title'] as String? ?? id,
      status: ManagedGameStatus.values.firstWhere(
        (value) => value.name == data['status'],
        orElse: () => ManagedGameStatus.draft,
      ),
      schedule: data['schedule'] is Map
          ? Map<String, dynamic>.from(data['schedule'] as Map)
          : const {},
      platform: (data['platform'] as List<dynamic>? ?? const [])
          .map((value) => value.toString())
          .toList(growable: false),
      minimumAppVersion: data['minimumAppVersion'] as String? ?? '1.0.0',
      featured: data['featured'] as bool? ?? false,
      rollout: (data['rollout'] as num?)?.clamp(0, 100).toInt() ?? 100,
      premium: data['premium'] as bool? ?? false,
      description: data['description'] as String? ?? '',
    );
  }

  bool isPlayableAt(DateTime now) {
    if (status == ManagedGameStatus.live) return true;
    if (status != ManagedGameStatus.scheduled) return false;

    final startsAt = _parseDate(schedule['startsAt']);
    final endsAt = _parseDate(schedule['endsAt']);
    return (startsAt == null || !now.isBefore(startsAt)) &&
        (endsAt == null || !now.isAfter(endsAt));
  }

  static DateTime? _parseDate(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}

class RiddaroHome extends StatelessWidget {
  const RiddaroHome({
    super.key,
    this.catalogStream,
    required this.economy,
    this.dailyReward,
  });

  final Stream<List<ManagedGame>>? catalogStream;
  final RiddaroEconomyState economy;
  final RiddaroDailyReward? dailyReward;

  static const fallbackGames = [
    ManagedGame(
      id: 'gridset',
      title: 'Gridset',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['android', 'ios', 'web', 'windows', 'macos', 'linux'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
      description: 'Shape the board. Find the pattern.',
    ),
    ManagedGame(
      id: 'nova-squadron',
      title: 'Nova Squadron',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['android', 'ios', 'web', 'windows', 'macos', 'linux'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
      description: 'Form up. Clear the swarm.',
    ),
    ManagedGame(
      id: 'duelwing',
      title: 'Duelwing',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['android', 'ios', 'web', 'windows', 'macos', 'linux'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
      description: 'Build. Duel. Outfly.',
    ),
    ManagedGame(
      id: 'fright-flight-clone',
      title: 'Fright Flight Clone',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['android', 'ios', 'web', 'windows', 'macos', 'linux'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
      description: 'Compare the standalone recreation.',
    ),
    ManagedGame(
      id: 'skybound',
      title: 'Skybound',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['android', 'ios', 'web', 'windows', 'macos', 'linux'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
      description: 'One tap. Clear the way.',
    ),
    ManagedGame(
      id: 'snake',
      title: 'Snake',
      status: ManagedGameStatus.live,
      schedule: {},
      platform: ['android', 'ios', 'web', 'windows', 'macos', 'linux'],
      minimumAppVersion: '1.0.0',
      featured: true,
      rollout: 100,
      premium: false,
      description: 'Chase the spark. Grow your trail.',
    ),
  ];

  static Stream<List<ManagedGame>> get defaultCatalogStream {
    if (Firebase.apps.isEmpty) {
      return Stream<List<ManagedGame>>.value(fallbackGames);
    }
    return FirebaseFirestore.instance
        .collection('catalog')
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isEmpty) return fallbackGames;
          final remote = snapshot.docs
              .map(ManagedGame.fromSnapshot)
              .where((game) => game.isPlayableAt(DateTime.now()))
              .toList(growable: false);
          return mergeCatalogWithFallback(remote);
        })
        .handleError((Object _, StackTrace _) => fallbackGames);
  }

  static List<ManagedGame> mergeCatalogWithFallback(List<ManagedGame> remote) {
    final remoteById = {for (final game in remote) game.id.toLowerCase(): game};
    final merged = <ManagedGame>[...remote];
    for (final fallback in fallbackGames.where(
      (game) =>
          game.id == 'nova-squadron' ||
          game.id == 'duelwing' ||
          game.id == 'skystrike' ||
          game.id == 'fright-flight-clone',
    )) {
      if (!remoteById.containsKey(fallback.id)) merged.add(fallback);
    }
    return merged;
  }

  void _openConsentSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F2E8),
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            bool analytics = false;
            bool crashReporting = false;
            bool loaded = false;

            Future<void> loadPreferences() async {
              if (loaded) return;
              analytics = await ConsentPreferences.analyticsEnabled();
              crashReporting = await ConsentPreferences.crashReportingEnabled();
              loaded = true;
              if (sheetContext.mounted) setSheetState(() {});
            }

            loadPreferences();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Privacy and consent',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF17202A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Optional analytics and diagnostics are off until you enable them.',
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Analytics'),
                    subtitle: const Text(
                      'Share app usage and gameplay trends.',
                    ),
                    value: analytics,
                    onChanged: (value) async {
                      await ConsentPreferences.setAnalytics(value);
                      setSheetState(() => analytics = value);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Crash reporting'),
                    subtitle: const Text(
                      'Share diagnostics to help fix crashes.',
                    ),
                    value: crashReporting,
                    onChanged: (value) async {
                      await ConsentPreferences.setCrashReporting(value);
                      setSheetState(() => crashReporting = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetContext).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const LegalDocumentPage(
                                document: LegalDocument.privacy,
                              ),
                            ),
                          );
                        },
                        child: const Text('Privacy Policy'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetContext).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const LegalDocumentPage(
                                document: LegalDocument.terms,
                              ),
                            ),
                          );
                        },
                        child: const Text('Terms'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openAccountPage(BuildContext context) {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    final signedIn = user != null && !user.isAnonymous;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => signedIn ? const ProfilePage() : const SignInPage(),
      ),
    );
  }

  // Legacy in-app account sheet; retained temporarily during route migration.
  // ignore: unused_element
  void _openAccountSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF7F2E8),
      showDragHandle: true,
      builder: (sheetContext) {
        final email = TextEditingController();
        final password = TextEditingController();
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              final user = Firebase.apps.isEmpty
                  ? null
                  : FirebaseAuth.instance.currentUser;
              final signedIn = user != null && !user.isAnonymous;
              String? error;
              Future<void> submit(bool create) async {
                try {
                  if (create) {
                    await GuestSession.instance.createAccount(
                      email.text.trim(),
                      password.text,
                    );
                  } else {
                    await GuestSession.instance.signInWithEmail(
                      email.text.trim(),
                      password.text,
                    );
                  }
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                } on FirebaseAuthException catch (exception) {
                  setSheetState(() {
                    error = exception.message ?? 'Account action failed.';
                  });
                }
              }

              if (signedIn) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your account',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF17202A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(user.email ?? 'Signed in'),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF356B64),
                      ),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        await GuestSession.instance.ensureInitialized();
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                      child: const Text('Sign out'),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF9A4D43),
                      ),
                      onPressed: () async {
                        final confirmed =
                            await showDialog<bool>(
                              context: sheetContext,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text(
                                  'Delete account and progress?',
                                ),
                                content: const Text(
                                  'This permanently removes your account, cloud progress, and local Riddaro progress. This cannot be undone.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF9A4D43),
                                    ),
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            ) ??
                            false;
                        if (!confirmed) return;
                        try {
                          await GuestSession.instance
                              .deleteAccountAndLocalProgress();
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        } on FirebaseAuthException catch (exception) {
                          if (exception.code != 'requires-recent-login') {
                            if (sheetContext.mounted) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    exception.message ??
                                        'Could not delete account.',
                                  ),
                                ),
                              );
                            }
                            return;
                          }
                          final providerData =
                              FirebaseAuth.instance.currentUser?.providerData;
                          final providerId =
                              providerData == null || providerData.isEmpty
                              ? null
                              : providerData.first.providerId;
                          if (providerId == null || providerId == 'password') {
                            if (sheetContext.mounted) {
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Sign in again with your password, then retry account deletion.',
                                  ),
                                ),
                              );
                            }
                            return;
                          }
                          await GuestSession.instance
                              .reauthenticateWithProvider(providerId);
                          await GuestSession.instance
                              .deleteAccountAndLocalProgress();
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                        }
                      },
                      child: const Text('Delete account and progress'),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(sheetContext).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const LegalDocumentPage(
                                  document: LegalDocument.privacy,
                                ),
                              ),
                            );
                          },
                          child: const Text('Privacy Policy'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(sheetContext).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const LegalDocumentPage(
                                  document: LegalDocument.terms,
                                ),
                              ),
                            );
                          },
                          child: const Text('Terms'),
                        ),
                      ],
                    ),
                  ],
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Save your progress',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF17202A),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      error!,
                      style: const TextStyle(color: Color(0xFF9A4D43)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF356B64),
                          ),
                          onPressed: () => submit(false),
                          child: const Text('Sign in'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => submit(true),
                          child: const Text('Create account'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 920;

    return StreamBuilder<List<ManagedGame>>(
      stream: catalogStream ?? defaultCatalogStream,
      initialData: fallbackGames,
      builder: (context, snapshot) {
        final games = (snapshot.data ?? fallbackGames)
            .where(
              (game) => fallbackGames.any(
                (supported) => supported.id == game.id.toLowerCase(),
              ),
            )
            .toList();
        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 20 : 48,
                    20,
                    compact ? 20 : 48,
                    0,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF356B64),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.extension_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'RIDDARO',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const Spacer(),
                        if (!compact) ...[
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7EFE9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${economy.coins} Coins  •  ${economy.gems} Gems',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Settings',
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const SettingsPage(),
                              ),
                            ),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                          IconButton(
                            tooltip: 'Achievements',
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const AchievementsPage(),
                              ),
                            ),
                            icon: const Icon(Icons.emoji_events_outlined),
                          ),
                          IconButton(
                            tooltip: 'Help',
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const HelpPage(),
                              ),
                            ),
                            icon: const Icon(Icons.help_outline_rounded),
                          ),
                          IconButton(
                            tooltip: 'Privacy and consent',
                            onPressed: () => _openConsentSheet(context),
                            icon: const Icon(Icons.privacy_tip_outlined),
                          ),
                        ],
                        IconButton(
                          tooltip: 'Account',
                          onPressed: () => _openAccountPage(context),
                          icon: const Icon(Icons.person_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                if (dailyReward != null)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 20 : 48,
                      12,
                      compact ? 20 : 48,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: RiddaroCard(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              color: Color(0xFF356B64),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Daily streak ${dailyReward!.streak}: '
                                '+${dailyReward!.coins} Coins'
                                '${dailyReward!.gems > 0 ? ' and +${dailyReward!.gems} Gems' : ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 20 : 48,
                    42,
                    compact ? 20 : 48,
                    22,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: RiddaroPageHeader(
                      title: 'A little challenge\nevery day.',
                      subtitle: 'Pick a quick challenge and make today count.',
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 48),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final game = games[index];
                      final reduceMotion = MediaQuery.disableAnimationsOf(
                        context,
                      );
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                        duration: reduceMotion
                            ? Duration.zero
                            : RiddaroMotion.duration +
                                  Duration(milliseconds: index * 70),
                        curve: RiddaroMotion.curve,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                reduceMotion ? 0 : 16 * (1 - value),
                              ),
                              child: child,
                            ),
                          );
                        },
                        child: Semantics(
                          container: true,
                          button: true,
                          label: '${game.title}. ${game.description}',
                          child: RiddaroCard(
                            onTap: () => _openGame(context, game),
                            color: _gameColor(index),
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: Image.asset(
                                        _gameGlyphAsset(game.id),
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                                  Icons.extension_rounded,
                                                  size: 32,
                                                ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: RiddaroColors.surface.withValues(
                                          alpha: 0.82,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          RiddaroRadii.pill,
                                        ),
                                      ),
                                      child: const Text(
                                        'Play',
                                        style: TextStyle(
                                          color: RiddaroColors.ink,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  game.title,
                                  style: const TextStyle(
                                    color: RiddaroColors.ink,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  game.description,
                                  style: const TextStyle(
                                    color: RiddaroColors.ink,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }, childCount: games.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: compact ? 1 : 3,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: compact ? 190 : 220,
                    ),
                  ),
                ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (index) {
              if (index == 1) {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const ArchivePage()),
                );
              } else if (index == 2) {
                Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const RankingsPage()),
                );
              }
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.grid_view_rounded),
                label: 'Play',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_rounded),
                label: 'Archive',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Rankings',
              ),
            ],
          ),
        );
      },
    );
  }

  static Color _gameColor(int index) {
    const colors = [
      RiddaroColors.tealLight,
      RiddaroColors.coral,
      RiddaroColors.gold,
    ];
    return colors[index % colors.length];
  }

  static String _gameGlyphAsset(String gameId) {
    return AppAssets.gameGlyph(gameId);
  }

  void _openGame(BuildContext context, ManagedGame game) {
    final id = game.id.toLowerCase();
    if (id == 'nova-squadron' || game.title.toLowerCase() == 'nova squadron') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const NovaSquadronPage()),
      );
    } else if (id == 'duelwing' ||
        id == 'skystrike' ||
        game.title.toLowerCase() == 'duelwing' ||
        game.title.toLowerCase() == 'skystrike') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const SkystrikePage()),
      );
    } else if (id == 'fright-flight-clone' ||
        game.title.toLowerCase() == 'fright flight clone') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const FrightFlightClonePage()),
      );
    } else if (id == 'skybound' || game.title.toLowerCase() == 'skybound') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const FlappyGamePage()),
      );
    } else if (id == 'snake' || game.title.toLowerCase() == 'snake') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const SnakeGamePage()),
      );
    } else if (id == 'gridset' || game.title.toLowerCase() == 'gridset') {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => const GridsetGamePage()),
      );
    }
  }
}

class GameGlyphPainter extends CustomPainter {
  const GameGlyphPainter(this.gameId);

  final String gameId;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = const Color(0xFF17202A);
    final accent = Paint()..color = const Color(0xFFF7F2E8);

    if (gameId.toLowerCase() == 'nova-squadron') {
      final ship = Path()
        ..moveTo(size.width * 0.50, size.height * 0.12)
        ..lineTo(size.width * 0.76, size.height * 0.82)
        ..lineTo(size.width * 0.50, size.height * 0.68)
        ..lineTo(size.width * 0.24, size.height * 0.82)
        ..close();
      canvas.drawPath(ship, ink);
      canvas.drawCircle(
        Offset(size.width * 0.50, size.height * 0.38),
        size.width * 0.07,
        accent,
      );
      return;
    }

    if (gameId.toLowerCase() == 'skybound') {
      canvas.drawArc(
        Rect.fromLTWH(
          size.width * 0.12,
          size.height * 0.18,
          size.width * 0.76,
          size.height * 0.64,
        ),
        -2.75,
        2.25,
        false,
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.10
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.30),
        size.width * 0.10,
        accent,
      );
      final wing = Path()
        ..moveTo(size.width * 0.42, size.height * 0.54)
        ..lineTo(size.width * 0.74, size.height * 0.68)
        ..lineTo(size.width * 0.42, size.height * 0.76)
        ..close();
      canvas.drawPath(wing, ink);
      return;
    }

    if (gameId.toLowerCase() == 'duelwing' ||
        gameId.toLowerCase() == 'skystrike') {
      final leftWing = Path()
        ..moveTo(size.width * 0.48, size.height * 0.50)
        ..lineTo(size.width * 0.10, size.height * 0.24)
        ..lineTo(size.width * 0.30, size.height * 0.72)
        ..close();
      final rightWing = Path()
        ..moveTo(size.width * 0.52, size.height * 0.50)
        ..lineTo(size.width * 0.90, size.height * 0.24)
        ..lineTo(size.width * 0.70, size.height * 0.72)
        ..close();
      canvas.drawPath(leftWing, ink);
      canvas.drawPath(rightWing, ink);
      canvas.drawCircle(
        Offset(size.width * 0.50, size.height * 0.50),
        size.width * 0.10,
        accent,
      );
      canvas.drawCircle(
        Offset(size.width * 0.50, size.height * 0.50),
        size.width * 0.045,
        ink,
      );
      return;
    }

    if (gameId.toLowerCase() == 'snake') {
      final path = Path()
        ..moveTo(size.width * 0.12, size.height * 0.66)
        ..quadraticBezierTo(
          size.width * 0.25,
          size.height * 0.16,
          size.width * 0.52,
          size.height * 0.42,
        )
        ..quadraticBezierTo(
          size.width * 0.82,
          size.height * 0.70,
          size.width * 0.88,
          size.height * 0.22,
        );
      canvas.drawPath(
        path,
        ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.14
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(size.width * 0.88, size.height * 0.20),
        size.width * 0.11,
        accent,
      );
      return;
    }

    if (gameId.toLowerCase() == 'gridset') {
      final cell = size.width / 3;
      for (var row = 0; row < 3; row++) {
        for (var column = 0; column < 3; column++) {
          if ((row + column) % 2 == 0) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(
                  column * cell + 2,
                  row * cell + 2,
                  cell - 4,
                  cell - 4,
                ),
                Radius.circular(cell * 0.18),
              ),
              ink,
            );
          }
        }
      }
      return;
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(size.width * 0.16),
      ),
      ink,
    );
  }

  @override
  bool shouldRepaint(GameGlyphPainter oldDelegate) {
    return oldDelegate.gameId != gameId;
  }
}
