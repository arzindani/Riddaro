import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../guest_session.dart';
import 'sign_in_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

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
      passwordEnabled = providers.contains('password');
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
      await GuestSession.instance.sendEmailVerification();
      if (mounted) {
        setState(() {
          message = 'Account created. Verification email sent.';
        });
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(
          () => message = exception.message ?? 'Could not create account.',
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _resendVerification() async {
    try {
      await GuestSession.instance.sendEmailVerification();
      if (mounted) setState(() => message = 'Verification email sent.');
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(
          () => message = exception.message ?? 'Could not resend verification.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        backgroundColor: const Color(0xFFF7F2E8),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(compact ? 20 : 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Join Riddaro',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Create an account to sync progress, rankings, and preferences.',
                ),
                const SizedBox(height: 20),
                if (!providersLoaded)
                  const Center(child: CircularProgressIndicator())
                else if (!passwordEnabled)
                  const Text('Email and password account creation is disabled.')
                else ...[
                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPassword,
                    obscureText: true,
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
                      style: const TextStyle(color: Color(0xFF9A4D43)),
                    ),
                    if (FirebaseAuth.instance.currentUser?.emailVerified ==
                        false)
                      TextButton(
                        onPressed: loading ? null : _resendVerification,
                        child: const Text('Resend verification email'),
                      ),
                  ],
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const SignInPage(),
                      ),
                    ),
                    child: const Text('Already have an account? Sign in'),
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
