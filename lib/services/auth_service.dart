import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

const String _baseUrl = 'https://adp-plus-review.vercel.app';

const String _kAppleUserIdKey = 'auth.apple_user_id';
const String _kAppleEmailKey = 'auth.apple_email';
const String _kAppleNameKey = 'auth.apple_name';

class AuthSession {
  final String appleUserId;
  final String? email;
  final String? name;

  AuthSession({required this.appleUserId, this.email, this.name});
}

class AuthService {
  /// Returns the persisted Apple sign-in session, or null if not signed in.
  Future<AuthSession?> getCurrentSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_kAppleUserIdKey);
    if (id == null || id.isEmpty) return null;
    return AuthSession(
      appleUserId: id,
      email: prefs.getString(_kAppleEmailKey),
      name: prefs.getString(_kAppleNameKey),
    );
  }

  /// Triggers the Sign in with Apple system flow, then notifies the backend.
  /// Throws SignInWithAppleAuthorizationException on user cancel or platform error.
  Future<AuthSession> signInWithApple({required String sessionId}) async {
    // 1. Trigger Apple's system sign-in sheet — Apple enforces 2FA here.
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final appleUserId = credential.userIdentifier ?? '';
    if (appleUserId.isEmpty) {
      throw Exception('Apple did not return a user identifier');
    }

    // Apple only returns email/name on FIRST sign-in. Capture them now if present.
    final email = credential.email;
    final fullName = [credential.givenName, credential.familyName]
        .where((s) => s != null && s.isNotEmpty)
        .join(' ');

    // 2. Notify backend so it can record the auth and tie it to the session.
    try {
      await http.post(
        Uri.parse('$_baseUrl/api/auth-apple'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'sid': sessionId,
          'apple_user_id': appleUserId,
          'identity_token': credential.identityToken,
          'authorization_code': credential.authorizationCode,
          if (email != null) 'email': email,
          if (fullName.isNotEmpty) 'name': fullName,
        }),
      );
    } catch (_) {
      // Best-effort. Local sign-in still proceeds — the user is authenticated
      // by Apple regardless of whether our backend records the event.
    }

    // 3. Persist locally so the user stays signed in across launches.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAppleUserIdKey, appleUserId);
    if (email != null) await prefs.setString(_kAppleEmailKey, email);
    if (fullName.isNotEmpty) await prefs.setString(_kAppleNameKey, fullName);

    return AuthSession(
      appleUserId: appleUserId,
      email: email ?? prefs.getString(_kAppleEmailKey),
      name: fullName.isNotEmpty ? fullName : prefs.getString(_kAppleNameKey),
    );
  }

  /// Clears local sign-in state. (Apple does not provide a programmatic sign-out.)
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAppleUserIdKey);
    await prefs.remove(_kAppleEmailKey);
    await prefs.remove(_kAppleNameKey);
  }
}
