import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firebase_options.dart';
import 'nova_squadron.dart';
import 'duelwing.dart';
import 'flappy_game.dart';
import 'snake_game.dart';
import 'gridset_game.dart';
import 'legal.dart';
import 'guest_session.dart';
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
  const facebookAppId = String.fromEnvironment('FACEBOOK_APP_ID');
  if (kIsWeb && facebookAppId.isNotEmpty) {
    await FacebookAuth.instance.webAndDesktopInitialize(
      appId: facebookAppId,
      cookie: true,
      xfbml: true,
      version: 'v21.0',
    );
  }
  if (Firebase.apps.isNotEmpty) {
    const googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
    await GoogleSignIn.instance.initialize(
      clientId: googleClientId.isEmpty ? null : googleClientId,
    );
  }
  await AppTelemetry.applyConsent();
  AppTelemetry.installErrorHandlers();
  runApp(const RiddaroApp());
}

class RiddaroApp extends StatelessWidget {
  const RiddaroApp({super.key, this.catalogStream});

  final Stream<List<ManagedGame>>? catalogStream;

  @override
  Widget build(BuildContext context) {
    const paper = Color(0xFFF7F2E8);

    return MaterialApp(
      title: 'Riddaro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF356B64),
          surface: paper,
        ),
      ),
      home: RiddaroHome(catalogStream: catalogStream),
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
  const RiddaroHome({super.key, this.catalogStream});

  final Stream<List<ManagedGame>>? catalogStream;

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
      (game) => game.id == 'nova-squadron' || game.id == 'duelwing',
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
            bool personalized = false;
            bool loaded = false;

            Future<void> loadPreferences() async {
              if (loaded) return;
              analytics = await ConsentPreferences.analyticsEnabled();
              crashReporting = await ConsentPreferences.crashReportingEnabled();
              personalized = await ConsentPreferences.personalizedEnabled();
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
                      await AppTelemetry.applyConsent();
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
                      await AppTelemetry.applyConsent();
                      setSheetState(() => crashReporting = value);
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Personalized recommendations'),
                    subtitle: const Text(
                      'Allow Riddaro to adapt suggestions from your activity.',
                    ),
                    value: personalized,
                    onChanged: (value) async {
                      await ConsentPreferences.setPersonalized(value);
                      setSheetState(() => personalized = value);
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
              bool createAccountMode = false;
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
                final linkedProviders = GuestSession.instance
                    .linkedProviderIds();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundImage: user.photoURL == null
                              ? null
                              : NetworkImage(user.photoURL!),
                          backgroundColor: const Color(0xFF6D9F96),
                          foregroundColor: const Color(0xFF17202A),
                          child: user.photoURL == null
                              ? Text(
                                  (user.displayName?.isNotEmpty == true
                                          ? user.displayName![0]
                                          : 'R')
                                      .toUpperCase(),
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName?.isNotEmpty == true
                                    ? user.displayName!
                                    : 'Riddaro player',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(user.email ?? 'Signed in'),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit display name',
                          onPressed: () async {
                            final controller = TextEditingController(
                              text: user.displayName ?? '',
                            );
                            final name = await showDialog<String>(
                              context: sheetContext,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Display name'),
                                content: TextField(
                                  controller: controller,
                                  autofocus: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Name',
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.of(
                                      dialogContext,
                                    ).pop(controller.text),
                                    child: const Text('Save'),
                                  ),
                                ],
                              ),
                            );
                            if (name == null || name.trim().isEmpty) return;
                            await GuestSession.instance.updateProfile(
                              displayName: name,
                            );
                            setSheetState(() {});
                          },
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Linked sign-in methods',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: linkedProviders
                          .map(
                            (providerId) => Chip(
                              label: Text(_providerLabel(providerId)),
                              onDeleted: linkedProviders.length > 1
                                  ? () async {
                                      try {
                                        await GuestSession.instance
                                            .unlinkProvider(providerId);
                                        setSheetState(() {});
                                      } on FirebaseAuthException catch (
                                        exception
                                      ) {
                                        setSheetState(() {
                                          error =
                                              exception.message ??
                                              'Could not unlink provider.';
                                        });
                                      }
                                    }
                                  : null,
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Add sign-in method',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithGoogle();
                            setSheetState(() {});
                          },
                          child: const Text('Google'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithApple();
                            setSheetState(() {});
                          },
                          child: const Text('Apple'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithGitHub();
                            setSheetState(() {});
                          },
                          child: const Text('GitHub'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithMicrosoft();
                            setSheetState(() {});
                          },
                          child: const Text('Microsoft'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithFacebook();
                            setSheetState(() {});
                          },
                          child: const Text('Facebook'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithTwitter();
                            setSheetState(() {});
                          },
                          child: const Text('Twitter/X'),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            await GuestSession.instance.signInWithYahoo();
                            setSheetState(() {});
                          },
                          child: const Text('Yahoo'),
                        ),
                      ],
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
                        await GuestSession.instance
                            .deleteAccountAndLocalProgress();
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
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
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Sign in'),
                        selected: !createAccountMode,
                        onSelected: (_) =>
                            setSheetState(() => createAccountMode = false),
                      ),
                      ChoiceChip(
                        label: const Text('Create account'),
                        selected: createAccountMode,
                        onSelected: (_) =>
                            setSheetState(() => createAccountMode = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                          onPressed: () => submit(createAccountMode),
                          child: Text(
                            createAccountMode ? 'Create account' : 'Sign in',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () =>
                              setSheetState(() => createAccountMode = false),
                          child: const Text('Continue as guest'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: Firebase.apps.isEmpty
                            ? null
                            : () async {
                                try {
                                  await GuestSession.instance
                                      .signInWithGoogle();
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                } on FirebaseAuthException catch (exception) {
                                  setSheetState(() {
                                    error =
                                        exception.message ??
                                        'Google sign-in failed.';
                                  });
                                } catch (_) {
                                  setSheetState(() {
                                    error = 'Google sign-in was cancelled.';
                                  });
                                }
                              },
                        icon: const Icon(Icons.account_circle_outlined),
                        label: const Text('Google'),
                      ),
                      OutlinedButton.icon(
                        onPressed: Firebase.apps.isEmpty
                            ? null
                            : () async {
                                try {
                                  await GuestSession.instance.signInWithApple();
                                  if (sheetContext.mounted) {
                                    Navigator.of(sheetContext).pop();
                                  }
                                } on FirebaseAuthException catch (exception) {
                                  setSheetState(() {
                                    error =
                                        exception.message ??
                                        'Apple sign-in failed.';
                                  });
                                } catch (_) {
                                  setSheetState(() {
                                    error = 'Sign in with Apple was cancelled.';
                                  });
                                }
                              },
                        icon: const Icon(Icons.apple),
                        label: const Text('Apple'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await GuestSession.instance.signInWithGitHub();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          } on FirebaseAuthException catch (exception) {
                            setSheetState(() {
                              error =
                                  exception.message ?? 'GitHub sign-in failed.';
                            });
                          } catch (_) {
                            setSheetState(() {
                              error = 'GitHub sign-in was cancelled.';
                            });
                          }
                        },
                        icon: const Icon(Icons.code_rounded),
                        label: const Text('GitHub'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await GuestSession.instance.signInWithMicrosoft();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          } on FirebaseAuthException catch (exception) {
                            setSheetState(() {
                              error =
                                  exception.message ??
                                  'Microsoft sign-in failed.';
                            });
                          } catch (_) {
                            setSheetState(() {
                              error = 'Microsoft sign-in was cancelled.';
                            });
                          }
                        },
                        icon: const Icon(Icons.window_rounded),
                        label: const Text('Microsoft'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await GuestSession.instance.signInWithFacebook();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          } on FirebaseAuthException catch (exception) {
                            setSheetState(() {
                              error =
                                  exception.message ??
                                  'Facebook sign-in failed.';
                            });
                          } catch (_) {
                            setSheetState(() {
                              error = 'Facebook sign-in was cancelled.';
                            });
                          }
                        },
                        icon: const Icon(Icons.facebook_rounded),
                        label: const Text('Facebook'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await GuestSession.instance.signInWithTwitter();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          } on FirebaseAuthException catch (exception) {
                            setSheetState(() {
                              error =
                                  exception.message ??
                                  'Twitter/X sign-in failed.';
                            });
                          } catch (_) {
                            setSheetState(() {
                              error = 'Twitter/X sign-in was cancelled.';
                            });
                          }
                        },
                        icon: const Icon(Icons.alternate_email_rounded),
                        label: const Text('Twitter/X'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await GuestSession.instance.signInWithYahoo();
                            if (sheetContext.mounted) {
                              Navigator.of(sheetContext).pop();
                            }
                          } on FirebaseAuthException catch (exception) {
                            setSheetState(() {
                              error =
                                  exception.message ?? 'Yahoo sign-in failed.';
                            });
                          } catch (_) {
                            setSheetState(() {
                              error = 'Yahoo sign-in was cancelled.';
                            });
                          }
                        },
                        icon: const Icon(Icons.mail_outline_rounded),
                        label: const Text('Yahoo'),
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
    final compact = MediaQuery.sizeOf(context).width < 720;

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
                        IconButton(
                          tooltip: 'Privacy and consent',
                          onPressed: () => _openConsentSheet(context),
                          icon: const Icon(Icons.privacy_tip_outlined),
                        ),
                        IconButton(
                          tooltip: 'Account',
                          onPressed: () => _openAccountSheet(context),
                          icon: const Icon(Icons.person_outline_rounded),
                        ),
                      ],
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
                  sliver: const SliverToBoxAdapter(
                    child: Text(
                      'A little challenge\nevery day.',
                      style: TextStyle(
                        color: Color(0xFF17202A),
                        fontSize: 40,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 48),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final game = games[index];
                      return Material(
                        color: _gameColor(index),
                        borderRadius: BorderRadius.circular(24),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openGame(context, game),
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Image.asset(_gameGlyphAsset(game.id)),
                                ),
                                const Spacer(),
                                Text(
                                  game.title,
                                  style: const TextStyle(
                                    color: Color(0xFF17202A),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  game.description,
                                  style: const TextStyle(
                                    color: Color(0xFF17202A),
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
                label: 'Stats',
              ),
            ],
          ),
        );
      },
    );
  }

  static String _providerLabel(String providerId) {
    switch (providerId) {
      case 'google.com':
        return 'Google';
      case 'apple.com':
        return 'Apple';
      case 'facebook.com':
        return 'Facebook';
      case 'github.com':
        return 'GitHub';
      case 'microsoft.com':
        return 'Microsoft';
      case 'twitter.com':
        return 'Twitter/X';
      case 'yahoo.com':
        return 'Yahoo';
      case 'password':
        return 'Email';
      default:
        return providerId;
    }
  }

  static Color _gameColor(int index) {
    const colors = [Color(0xFF6D9F96), Color(0xFFD18A70), Color(0xFFD2B36B)];
    return colors[index % colors.length];
  }

  static String _gameGlyphAsset(String gameId) {
    switch (gameId.toLowerCase()) {
      case 'nova-squadron':
        return 'assets/games/nova-squadron-128.png';
      case 'duelwing':
      case 'skystrike':
        return 'assets/games/duelwing-128.png';
      case 'skybound':
        return 'assets/games/skybound-128.png';
      case 'snake':
        return 'assets/games/snake-128.png';
      case 'gridset':
        return 'assets/games/gridset-128.png';
      default:
        return 'assets/games/gridset-128.png';
    }
  }

  void _openGame(BuildContext context, ManagedGame game) {
    final id = game.id.toLowerCase();
    AppTelemetry.gameSelected(id);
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
