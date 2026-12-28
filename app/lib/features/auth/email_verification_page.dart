import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../asset_registry.dart';
import '../../design/riddaro_theme.dart';
import '../../guest_session.dart';

class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({
    super.key,
    required this.email,
    this.initialMessage,
    this.initialError = false,
    this.onContinue,
  });

  final String email;
  final String? initialMessage;
  final bool initialError;
  final VoidCallback? onContinue;

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  late String? message;
  late bool messageIsError;
  bool sending = false;
  bool checking = false;
  bool emailVerified = false;
  late bool emailSent;

  @override
  void initState() {
    super.initState();
    message = widget.initialMessage;
    messageIsError = widget.initialError;
    emailSent = !widget.initialError;
  }

  Future<void> _resendVerification() async {
    setState(() {
      sending = true;
      message = null;
    });
    try {
      await GuestSession.instance.sendEmailVerification();
      if (mounted) {
        setState(() {
          message = 'A new verification email is on its way.';
          messageIsError = false;
          emailSent = true;
        });
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          message =
              exception.message ?? 'Could not resend the verification email.';
          messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _checkVerification() async {
    setState(() {
      checking = true;
      message = null;
    });
    try {
      final verified = await GuestSession.instance.reloadEmailVerification();
      if (mounted) {
        setState(() {
          emailVerified = verified;
          message = verified
              ? 'Email verified. You can continue to Riddaro.'
              : 'We have not received confirmation yet. Open the link in your email, then check again.';
          messageIsError = false;
        });
      }
    } on FirebaseAuthException catch (exception) {
      if (mounted) {
        setState(() {
          message =
              exception.message ?? 'Could not check email verification yet.';
          messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => checking = false);
    }
  }

  void _continue() {
    final onContinue = widget.onContinue;
    if (onContinue != null) {
      onContinue();
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    final colors = Theme.of(context).colorScheme;
    final busy = sending || checking;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your email'),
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
                    width: 80,
                    height: 80,
                    semanticLabel: 'Riddaro',
                  ),
                ),
                const SizedBox(height: RiddaroSpacing.lg),
                Icon(
                  emailVerified
                      ? Icons.verified_outlined
                      : Icons.mark_email_unread_outlined,
                  size: 48,
                  color: emailVerified ? colors.primary : colors.secondary,
                ),
                const SizedBox(height: RiddaroSpacing.md),
                Text(
                  emailVerified ? 'Email verified' : 'Check your inbox',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: RiddaroSpacing.sm),
                Text(
                  emailVerified
                      ? 'Your Riddaro account is ready.'
                      : emailSent
                      ? 'We sent a verification link to ${widget.email}. '
                            'Open the email and select Verify email. If it is not in your inbox, check your spam folder.'
                      : 'Your account was created, but the verification email was not sent. Try resending it, then check your inbox and spam folder.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (message != null) ...[
                  const SizedBox(height: RiddaroSpacing.md),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: messageIsError ? colors.error : colors.primary,
                    ),
                  ),
                ],
                const SizedBox(height: RiddaroSpacing.xl),
                FilledButton(
                  onPressed: busy
                      ? null
                      : emailVerified
                      ? _continue
                      : _checkVerification,
                  child: checking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          emailVerified
                              ? 'Continue to Riddaro'
                              : "I've verified my email",
                        ),
                ),
                const SizedBox(height: RiddaroSpacing.sm),
                OutlinedButton(
                  onPressed: busy || emailVerified ? null : _resendVerification,
                  child: sending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Resend verification email'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
