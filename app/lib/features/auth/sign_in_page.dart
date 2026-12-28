import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../asset_registry.dart';
import '../../guest_session.dart';
import '../../design/riddaro_theme.dart';
import 'sign_up_page.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, this.onAuthenticated});

  final VoidCallback? onAuthenticated;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;
  bool providersLoaded = false;
  String? message;
  Set<String> providers = const {};
  bool verificationRequired = false;
  bool messageIsError = true;

  @override
  void initState() {
    super.initState();
    _loadProviders();
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _loadProviders() async {
    final enabled = await GuestSession.instance.loadEnabledSignInProviders();
    if (!mounted) return;
    setState(() {
      providers = enabled;
      providersLoaded = true;
    });
  }

  Future<void> _signIn() async {
    setState(() {
      loading = true;
      message = null;
      verificationRequired = false;
      messageIsError = true;
    });
    try {
      await GuestSession.instance.signInWithEmail(
        email.text.trim(),
        password.text,
      );
      if (mounted) _completeSignIn();
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          verificationRequired = exception.code == 'email-not-verified';
          message = exception.message ?? 'Sign-in failed.';
          messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _resendVerification() async {
    setState(() {
      loading = true;
      message = null;
    });
    try {
      await GuestSession.instance.sendEmailVerification();
      if (mounted) {
        setState(() {
          message = 'Verification email sent.';
          messageIsError = false;
        });
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          message = exception.message ?? 'Could not resend verification email.';
          messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final target = email.text.trim();
    if (target.isEmpty) {
      setState(() => message = 'Enter your email first.');
      return;
    }
    try {
      await GuestSession.instance.sendPasswordResetEmail(target);
      if (mounted) {
        setState(() => message = 'Password reset email sent.');
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(
          () => message = exception.message ?? 'Could not send reset email.',
        );
      }
    }
  }

  Future<void> _provider(Future<void> Function() action) async {
    setState(() {
      loading = true;
      message = null;
    });
    try {
      await action();
      if (mounted) _completeSignIn();
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() => message = exception.message ?? 'Sign-in failed.');
      }
    } catch (_) {
      if (mounted) setState(() => message = 'Sign-in was cancelled.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _completeSignIn() {
    final onAuthenticated = widget.onAuthenticated;
    if (onAuthenticated != null) {
      onAuthenticated();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    final showEmailForm = providers.contains('password') || providers.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign in'),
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
                  'Riddaro',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: RiddaroSpacing.md),
                Text(
                  'Welcome back',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: RiddaroSpacing.sm),
                Text(
                  'Sign in to sync your account, preferences, and rankings.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: RiddaroSpacing.xl),
                if (!providersLoaded)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  if (showEmailForm) ...[
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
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
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => loading ? null : _signIn(),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: loading ? null : _signIn,
                      child: loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: loading ? null : _resetPassword,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  ],
                  if (Firebase.apps.isNotEmpty && providers.contains('google'))
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithGoogle,
                            ),
                      icon: const Icon(Icons.account_circle_outlined),
                      label: const Text('Continue with Google'),
                    ),
                  if (Firebase.apps.isNotEmpty &&
                      providers.contains('apple')) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithApple,
                            ),
                      icon: const Icon(Icons.apple),
                      label: const Text('Continue with Apple'),
                    ),
                  ],
                  if (Firebase.apps.isNotEmpty &&
                      providers.contains('facebook')) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithFacebook,
                            ),
                      icon: const Icon(Icons.facebook_rounded),
                      label: const Text('Continue with Facebook'),
                    ),
                  ],
                  if (Firebase.apps.isNotEmpty &&
                      providers.contains('github')) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithGitHub,
                            ),
                      icon: const Icon(Icons.code_rounded),
                      label: const Text('Continue with GitHub'),
                    ),
                  ],
                  if (Firebase.apps.isNotEmpty &&
                      providers.contains('microsoft')) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithMicrosoft,
                            ),
                      icon: const Icon(Icons.window_rounded),
                      label: const Text('Continue with Microsoft'),
                    ),
                  ],
                  if (Firebase.apps.isNotEmpty &&
                      providers.contains('twitter')) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithTwitter,
                            ),
                      icon: const Icon(Icons.alternate_email_rounded),
                      label: const Text('Continue with Twitter/X'),
                    ),
                  ],
                  if (Firebase.apps.isNotEmpty &&
                      providers.contains('yahoo')) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: loading
                          ? null
                          : () => _provider(
                              GuestSession.instance.signInWithYahoo,
                            ),
                      icon: const Icon(Icons.mail_outline_rounded),
                      label: const Text('Continue with Yahoo'),
                    ),
                  ],
                  if (message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      message!,
                      style: TextStyle(
                        color: messageIsError
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (verificationRequired)
                      TextButton(
                        onPressed: loading ? null : _resendVerification,
                        child: const Text('Resend verification email'),
                      ),
                  ],
                  const SizedBox(height: 12),
                  if (showEmailForm)
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('New to Riddaro?'),
                          TextButton(
                            onPressed: () =>
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => SignUpPage(
                                      onAuthenticated: widget.onAuthenticated,
                                    ),
                                  ),
                                ),
                            child: const Text('Sign up'),
                          ),
                        ],
                      ),
                    ),
                ],
                if (providersLoaded && providers.isEmpty) ...[
                  const SizedBox(height: RiddaroSpacing.md),
                  Text(
                    Firebase.apps.isEmpty
                        ? 'Account sign-in is unavailable while offline. Your progress stays on this device.'
                        : 'No sign-in providers were found. Email sign-in may work if it is enabled for your account.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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
