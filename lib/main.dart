import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/onboarding_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/chat_screen.dart';
import 'services/auth_service.dart';
import 'theme/noa_theme.dart';

/// Sentry DSN for crash reporting. Set via `--dart-define=SENTRY_DSN=...`
/// when building. Empty string disables Sentry — useful for local dev.
const String _sentryDsn = String.fromEnvironment('SENTRY_DSN', defaultValue: '');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // If no DSN configured, skip Sentry entirely (e.g., local dev).
  if (_sentryDsn.isEmpty) {
    runApp(const NoaApp());
    return;
  }

  await SentryFlutter.init(
    (options) {
      options.dsn = _sentryDsn;
      // Tag the environment so we can filter dev vs production crashes.
      options.environment = kReleaseMode ? 'production' : 'debug';
      // Adjust as user volume grows; 1.0 = capture everything.
      options.tracesSampleRate = kReleaseMode ? 0.2 : 1.0;
      // Don't send PII automatically — we'll attach our own structured context.
      options.sendDefaultPii = false;
    },
    appRunner: () => runApp(const NoaApp()),
  );
}

class NoaApp extends StatelessWidget {
  const NoaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Noa',
      debugShowCheckedModeBanner: false,
      theme: noaTheme(),
      home: const AppEntry(),
    );
  }
}

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  final _auth = AuthService();
  bool? _onboardingComplete;
  bool? _signedIn;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final session = await _auth.getCurrentSession();
    if (!mounted) return;
    setState(() {
      _onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
      _signedIn = session != null;
    });
  }

  Future<void> _onSignedOut() async {
    await _auth.signOut();
    if (!mounted) return;
    setState(() => _signedIn = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_onboardingComplete == null || _signedIn == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: NoaColors.primary),
        ),
      );
    }

    // Step 1: onboarding pages (intro + disclaimer)
    if (!_onboardingComplete!) {
      return OnboardingScreen(
        onComplete: () {
          setState(() => _onboardingComplete = true);
        },
      );
    }

    // Step 2: Sign in with Apple gate (consumer-facing MFA)
    if (!_signedIn!) {
      return SignInScreen(
        onSignedIn: () {
          setState(() => _signedIn = true);
        },
      );
    }

    // Step 3: main app
    return ChatScreen(onSignOut: _onSignedOut);
  }
}
