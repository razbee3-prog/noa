import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../services/auth_service.dart';
import '../services/chat_service.dart';
import '../theme/noa_theme.dart';

/// Sign in with Apple gate. Shown after onboarding, before chat.
/// Required by Plaid security review: consumer-facing MFA before Plaid Link.
/// Apple's flow enforces Apple ID two-factor authentication at the platform level.
class SignInScreen extends StatefulWidget {
  final VoidCallback onSignedIn;

  const SignInScreen({super.key, required this.onSignedIn});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _auth = AuthService();
  final _chat = ChatService();
  bool _busy = false;
  String? _error;

  Future<void> _handleSignIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sessionId = _chat.generateSessionId();
      await _auth.signInWithApple(sessionId: sessionId);
      if (!mounted) return;
      widget.onSignedIn();
    } on SignInWithAppleAuthorizationException catch (e) {
      if (!mounted) return;
      // User cancelled — no error message, just reset.
      if (e.code == AuthorizationErrorCode.canceled) {
        setState(() => _busy = false);
        return;
      }
      setState(() {
        _busy = false;
        _error = 'Sign-in failed. Please try again.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Sign-in failed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NoaColors.surfaceMuted,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(NoaSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Brand mark
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [NoaColors.primary, NoaColors.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Center(
                    child: Text(
                      'N',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: NoaSpacing.lg),
              Text(
                'Welcome to Noa',
                textAlign: TextAlign.center,
                style: NoaTypography.heading.copyWith(fontSize: 26),
              ),
              const SizedBox(height: NoaSpacing.sm),
              Text(
                'Sign in to keep your conversations and connected accounts secure.',
                textAlign: TextAlign.center,
                style: NoaTypography.body.copyWith(color: NoaColors.textSecondary),
              ),
              const Spacer(),

              // Apple Sign-In button (Apple-styled per HIG)
              SignInWithAppleButton(
                onPressed: _busy ? () {} : _handleSignIn,
                style: SignInWithAppleButtonStyle.black,
                height: 50,
                borderRadius: BorderRadius.circular(12),
              ),

              if (_busy) ...[
                const SizedBox(height: NoaSpacing.md),
                const Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ],

              if (_error != null) ...[
                const SizedBox(height: NoaSpacing.md),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: NoaTypography.caption.copyWith(color: NoaColors.error),
                ),
              ],

              const SizedBox(height: NoaSpacing.lg),
              Text(
                'Apple secures sign-in with two-factor authentication. Noa never sees your Apple ID password.',
                textAlign: TextAlign.center,
                style: NoaTypography.caption.copyWith(color: NoaColors.textTertiary),
              ),
              const SizedBox(height: NoaSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
