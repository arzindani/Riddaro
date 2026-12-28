import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../asset_registry.dart';
import '../../guest_session.dart';
import '../../design/riddaro_theme.dart';
import 'email_verification_page.dart';
import 'sign_in_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key, this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  bool loading = false;
  String? message;
  bool passwordEnabled = false;
  bool providersLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    final providers = await GuestSession.instance.loadEnabledSignInProviders();
    if (!mounted) return;
    setState(() {
      passwordEnabled =
          providers.contains('password') ||
          (providers.isEmpty && Firebase.apps.isNotEmpty);
      providersLoaded = true;
    });
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (password.text.length < 6) {
      setState(() => message = 'Use at least 6 characters.');
      return;
    }
    if (password.text != confirmPassword.text) {
      setState(() => message = 'Passwords do not match.');
      return;
    }
    setState(() {
      loading = true;
      message = null;
    });
    try {
      await GuestSession.instance.createAccount(
        email.text.trim(),
        password.text,
      );
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          message = exception.message ?? 'Could not create account.';
          loading = false;
        });
      }
      return;
    }

    var initialMessage =
        'Verification email sent. Check your inbox and spam folder.';
    var initialError = false;
    try {
      await GuestSession.instance.sendEmailVerification();
    } on FirebaseAuthException catch (exception) {
      initialMessage =
          'Your account was created, but we could not send the verification email. '
          '${exception.message ?? 'Use the resend option to try again.'}';
      initialError = true;
    } finally {
      if (mounted) setState(() => loading = false);
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EmailVerificationPage(
          email: email.text.trim(),
          initialMessage: initialMessage,
          initialError: initialError,
          onContinue: widget.onAuthenticated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(compact ? 20 : 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset(
                    AppAssets.brandIcon,
                    width: 96,
                    height: 96,
                    semanticLabel: 'Riddaro',
                  ),
                ),
                const SizedBox(height: RiddaroSpacing.lg),
                Text(
                  'Create your account',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: RiddaroSpacing.sm),
                Text(
                  'Join Riddaro to sync progress, rankings, and preferences.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: RiddaroSpacing.xl),
                if (!providersLoaded)
                  const Center(child: CircularProgressIndicator())
                else if (!passwordEnabled)
                  Text(
                    Firebase.apps.isEmpty
                        ? 'Account creation is unavailable while offline. Your progress stays on this device.'
                        : 'Email and password account creation is not enabled.',
                    textAlign: TextAlign.center,
                  )
                else ...[
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPassword,
                    obscureText: true,
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => loading ? null : _createAccount(),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: loading ? null : _createAccount,
                    child: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Create account'),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
                if (providersLoaded) ...[
                  const SizedBox(height: RiddaroSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => SignInPage(
                            onAuthenticated: widget.onAuthenticated,
                          ),
                        ),
                      ),
                      child: const Text('Already have an account? Sign in'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
