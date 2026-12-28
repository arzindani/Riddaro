import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../guest_session.dart';
import '../../legal.dart';
import '../../design/riddaro_components.dart';
import '../../design/riddaro_theme.dart';
import '../settings/settings_page.dart';
import '../achievements/achievements_page.dart';
import '../support/help_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? message;
  Set<String> providersEnabled = const {};

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    final enabled = await GuestSession.instance.loadEnabledSignInProviders();
    if (mounted) setState(() => providersEnabled = enabled);
  }

  Future<void> _editName(User user) async {
    final controller = TextEditingController(text: user.displayName ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    await GuestSession.instance.updateProfile(displayName: name);
    if (mounted) setState(() {});
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    await GuestSession.instance.ensureInitialized();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _linkEmail() async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Link email and password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Link'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final linkedProviders = GuestSession.instance.linkedProviderIds();
    if (linkedProviders.contains('password')) {
      if (!mounted) return;
      final emailController = TextEditingController(
        text: FirebaseAuth.instance.currentUser?.email ?? '',
      );
      final passwordController = TextEditingController();
      final reauth = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Confirm your password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (reauth != true) return;
      try {
        await GuestSession.instance.reauthenticateWithPassword(
          emailController.text,
          passwordController.text,
        );
      } on FirebaseAuthException catch (exception) {
        if (mounted) {
          setState(
            () => message = exception.message ?? 'Could not reauthenticate.',
          );
        }
        return;
      }
    }
    try {
      await GuestSession.instance.linkEmailPassword(
        emailController.text,
        passwordController.text,
      );
      if (mounted) setState(() {});
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() => message = exception.message ?? 'Could not link email.');
      }
    }
  }

  Future<void> _linkProvider(String providerId) async {
    try {
      await GuestSession.instance.linkProvider(providerId);
      if (mounted) setState(() {});
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(
          () => message = exception.message ?? 'Could not link provider.',
        );
      }
    } catch (_) {
      if (mounted) setState(() => message = 'Could not link provider.');
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account and progress?'),
        content: const Text(
          'This permanently removes your account, cloud progress, and local Riddaro progress.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await GuestSession.instance.deleteAccountAndLocalProgress();
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (exception) {
      if (exception.code == 'requires-recent-login') {
        final providerData = FirebaseAuth.instance.currentUser?.providerData;
        final providerId = providerData == null || providerData.isEmpty
            ? null
            : providerData.first.providerId;
        if (providerId != null && providerId != 'password') {
          try {
            await GuestSession.instance.reauthenticateWithProvider(providerId);
            await GuestSession.instance.deleteAccountAndLocalProgress();
            if (!mounted) return;
            Navigator.of(context).pop();
          } on FirebaseAuthException catch (reauthException) {
            if (mounted) {
              setState(
                () => message =
                    reauthException.message ?? 'Could not reauthenticate.',
              );
            }
          } catch (_) {
            if (mounted) {
              setState(
                () => message = 'Could not reauthenticate or delete account.',
              );
            }
          }
          return;
        }
        final emailController = TextEditingController(
          text: FirebaseAuth.instance.currentUser?.email ?? '',
        );
        final passwordController = TextEditingController();
        if (!mounted) return;
        final reauth = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Confirm your password'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Continue'),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (reauth == true) {
          try {
            await GuestSession.instance.reauthenticateWithPassword(
              emailController.text,
              passwordController.text,
            );
            await GuestSession.instance.deleteAccountAndLocalProgress();
            if (!mounted) return;
            if (mounted) Navigator.of(context).pop();
          } on FirebaseAuthException catch (reauthException) {
            if (mounted) {
              setState(
                () => message =
                    reauthException.message ?? 'Could not reauthenticate.',
              );
            }
          }
        }
      } else if (mounted) {
        setState(
          () => message = exception.message ?? 'Could not delete account.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => message = 'Could not delete account or cloud progress.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    final compact = MediaQuery.sizeOf(context).width < 720;
    final providers = GuestSession.instance.linkedProviderIds();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: EdgeInsets.all(compact ? 20 : 32),
            children: [
              RiddaroCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundImage: user?.photoURL == null
                          ? null
                          : NetworkImage(user!.photoURL!),
                      backgroundColor: RiddaroColors.tealLight,
                      foregroundColor: RiddaroColors.tealDark,
                      child: user?.photoURL == null
                          ? Text(
                              (user?.displayName?.isNotEmpty == true
                                      ? user!.displayName![0]
                                      : 'R')
                                  .toUpperCase(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName?.isNotEmpty == true
                                ? user!.displayName!
                                : 'Riddaro player',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(user?.email ?? 'Signed in'),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit display name',
                      onPressed: user == null ? null : () => _editName(user),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Linked sign-in methods',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: providers
                    .map(
                      (providerId) => Chip(
                        label: Text(_providerLabel(providerId)),
                        onDeleted: providers.length > 1
                            ? () async {
                                try {
                                  await GuestSession.instance.unlinkProvider(
                                    providerId,
                                  );
                                  if (mounted) setState(() {});
                                } on FirebaseAuthException catch (exception) {
                                  if (mounted) {
                                    setState(() {
                                      message =
                                          exception.message ??
                                          'Could not unlink provider.';
                                    });
                                  }
                                }
                              }
                            : null,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (providersEnabled.contains('password') &&
                      !providers.contains('password'))
                    OutlinedButton(
                      onPressed: _linkEmail,
                      child: const Text('Link email'),
                    ),
                  for (final entry in const {
                    'google': 'google.com',
                    'apple': 'apple.com',
                    'facebook': 'facebook.com',
                    'github': 'github.com',
                    'microsoft': 'microsoft.com',
                    'twitter': 'twitter.com',
                    'yahoo': 'yahoo.com',
                  }.entries)
                    if (providersEnabled.contains(entry.key) &&
                        !providers.contains(entry.value))
                      OutlinedButton(
                        onPressed: () => _linkProvider(entry.value),
                        child: Text('Link ${entry.key}'),
                      ),
                ],
              ),
              if (message != null) ...[
                const SizedBox(height: 10),
                Text(
                  message!,
                  style: const TextStyle(color: Color(0xFF9A4D43)),
                ),
              ],
              const SizedBox(height: 24),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.emoji_events_outlined),
                title: const Text('Achievements'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const AchievementsPage(),
                  ),
                ),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('Help and support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(builder: (_) => const HelpPage()),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const LegalDocumentPage(
                      document: LegalDocument.privacy,
                    ),
                  ),
                ),
                child: const Text('Privacy and data'),
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF9A4D43),
                ),
                onPressed: _deleteAccount,
                child: const Text('Delete account and progress'),
              ),
            ],
          ),
        ),
      ),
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
}
