import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class GuestSession {
  GuestSession._();

  static final instance = GuestSession._();
  static Future<void> _unlinkQueue = Future<void>.value();

  Future<void> ensureInitialized() async {
    if (Firebase.apps.isEmpty) return;
    if (FirebaseAuth.instance.currentUser != null) return;
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } on FirebaseAuthException {
      // The app remains usable as a guest when Authentication is unavailable.
    } catch (_) {
      // Local guest features must not block the catalog or game UI.
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Password reset is unavailable while offline.',
      );
    }
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> saveProgress(
    String gameId,
    Map<String, dynamic> progress,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('progress_$gameId', _encodeProgress(progress));
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('progress')
          .doc(gameId)
          .set({
            ...progress,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    }
  }

  Future<Map<String, dynamic>?> loadProgress(String gameId) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString('progress_$gameId');
    if (encoded != null) return _decodeProgress(encoded);
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .doc(gameId)
        .get();
    final data = snapshot.data();
    if (data != null) {
      if (data.containsKey('rawKey') && data['rawValue'] != null) {
        final rawKey = data['rawKey'] as String;
        final rawValue = data['rawValue'];
        if (rawValue is bool) await preferences.setBool(rawKey, rawValue);
        if (rawValue is int) await preferences.setInt(rawKey, rawValue);
        if (rawValue is double) await preferences.setDouble(rawKey, rawValue);
        if (rawValue is String) await preferences.setString(rawKey, rawValue);
        if (rawValue is List) {
          await preferences.setStringList(rawKey, rawValue.cast<String>());
        }
      }
    }
    return data;
  }

  Future<Map<String, Object?>> loadEconomy() async {
    final preferences = await SharedPreferences.getInstance();
    final values = <String, Object?>{
      'coins': preferences.getInt('riddaro_coins') ?? 0,
      'gems': preferences.getInt('riddaro_gems') ?? 0,
      'dailyStreak': preferences.getInt('riddaro_daily_streak') ?? 0,
      'lastRewardDate': preferences.getString('riddaro_last_reward_date'),
    };
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          final snapshot = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
          final economy = snapshot.data()?['economy'];
          if (economy is Map) {
            final cloudCoins = economy['coins'];
            final cloudGems = economy['gems'];
            if (cloudCoins is int) {
              values['coins'] = cloudCoins > (values['coins'] as int)
                  ? cloudCoins
                  : values['coins'];
            }
            if (cloudGems is int) {
              values['gems'] = cloudGems > (values['gems'] as int)
                  ? cloudGems
                  : values['gems'];
            }
          }
        } catch (_) {}
      }
    }
    await preferences.setInt('riddaro_coins', values['coins'] as int);
    await preferences.setInt('riddaro_gems', values['gems'] as int);
    return values;
  }

  Future<void> saveEconomy({
    required int coins,
    required int gems,
    required int dailyStreak,
    String? lastRewardDate,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('riddaro_coins', coins);
    await preferences.setInt('riddaro_gems', gems);
    await preferences.setInt('riddaro_daily_streak', dailyStreak);
    if (lastRewardDate != null) {
      await preferences.setString('riddaro_last_reward_date', lastRewardDate);
    }
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'economy': {
            'coins': coins,
            'gems': gems,
            'dailyStreak': dailyStreak,
            'lastRewardDate': lastRewardDate,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }

  Future<void> savePreference(String key, Object value) async {
    final preferences = await SharedPreferences.getInstance();
    if (value is bool) {
      await preferences.setBool('preference_$key', value);
    } else if (value is int) {
      await preferences.setInt('preference_$key', value);
    } else if (value is double) {
      await preferences.setDouble('preference_$key', value);
    } else {
      await preferences.setString('preference_$key', value.toString());
    }
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('preferences')
            .doc('values')
            .set({
              key: value,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
      }
    }
  }

  Future<Map<String, Object?>> loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    final values = <String, Object?>{};
    for (final key in preferences.getKeys()) {
      if (key.startsWith('preference_')) {
        values[key.substring('preference_'.length)] = preferences.get(key);
      }
    }
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          final snapshot = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .collection('preferences')
              .doc('values')
              .get();
          final data = snapshot.data();
          if (data != null) {
            for (final entry in data.entries) {
              if (entry.key == 'updatedAt') continue;
              values[entry.key] = entry.value;
              final key = 'preference_${entry.key}';
              if (entry.value is bool) {
                await preferences.setBool(key, entry.value as bool);
              } else if (entry.value is int) {
                await preferences.setInt(key, entry.value as int);
              } else if (entry.value is double) {
                await preferences.setDouble(key, entry.value as double);
              } else {
                await preferences.setString(key, entry.value.toString());
              }
            }
          }
        } catch (_) {}
      }
    }
    return values;
  }

  Future<void> signInWithEmail(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Account sign-in is unavailable while offline.',
      );
    }
    await _signInWithCredential(
      EmailAuthProvider.credential(email: email.trim(), password: password),
      requireVerifiedEmail: true,
    );
  }

  Future<void> createAccount(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Account creation is unavailable while offline.',
      );
    }
    await _createEmailAccount(email.trim(), password);
  }

  Future<void> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Google sign-in is unavailable while offline.',
      );
    }
    if (kIsWeb) {
      await _signInWithAuthProvider(GoogleAuthProvider());
      return;
    }
    final googleUser = await GoogleSignIn.instance.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Google did not return an ID token.',
      );
    }
    await _signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  Future<void> signInWithApple() async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Apple sign-in is unavailable while offline.',
      );
    }
    if (!await SignInWithApple.isAvailable()) {
      throw FirebaseAuthException(
        code: 'unsupported-provider',
        message: 'Sign in with Apple is not available on this device.',
      );
    }
    final rawNonce = _createNonce();
    final nonce = sha256.convert(utf8.encode(rawNonce)).toString();
    const appleServiceId = String.fromEnvironment('APPLE_SERVICE_ID');
    const appleRedirectUri = String.fromEnvironment('APPLE_REDIRECT_URI');
    if (appleServiceId.isNotEmpty && appleRedirectUri.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-redirect-uri',
        message: 'Apple sign-in requires a configured HTTPS redirect URI.',
      );
    }
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
      webAuthenticationOptions: appleServiceId.isEmpty
          ? null
          : WebAuthenticationOptions(
              clientId: appleServiceId,
              redirectUri: appleRedirectUri.isEmpty
                  ? Uri.parse('https://invalid.apple.redirect')
                  : Uri.parse(appleRedirectUri),
            ),
    );
    if (credential.identityToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Apple did not return an ID token.',
      );
    }
    await _linkOrSignIn(
      OAuthProvider(
        'apple.com',
      ).credential(idToken: credential.identityToken, rawNonce: rawNonce),
    );
  }

  Future<void> signInWithFacebook() async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Facebook sign-in is unavailable while offline.',
      );
    }
    final result = await FacebookAuth.instance.login(
      permissions: const ['email', 'public_profile'],
    );
    if (result.status != LoginStatus.success || result.accessToken == null) {
      throw FirebaseAuthException(
        code: result.status.name,
        message: result.message ?? 'Facebook sign-in failed.',
      );
    }
    await _linkOrSignIn(
      FacebookAuthProvider.credential(result.accessToken!.tokenString),
    );
  }

  Future<void> signInWithGitHub() async {
    await _signInWithAuthProvider(GithubAuthProvider()..addScope('read:user'));
  }

  Future<void> signInWithMicrosoft() async {
    await _signInWithAuthProvider(
      OAuthProvider('microsoft.com')
        ..addScope('openid')
        ..addScope('profile')
        ..addScope('email'),
    );
  }

  Future<void> signInWithTwitter() async {
    await _signInWithAuthProvider(OAuthProvider('twitter.com'));
  }

  Future<void> signInWithYahoo() async {
    await _signInWithAuthProvider(OAuthProvider('yahoo.com'));
  }

  Future<void> _signInWithAuthProvider(AuthProvider provider) async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'This sign-in provider is unavailable while offline.',
      );
    }
    if (kIsWeb) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.isAnonymous) {
        await user.linkWithPopup(provider);
      } else {
        await FirebaseAuth.instance.signInWithPopup(provider);
      }
    } else {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.isAnonymous) {
        await user.linkWithProvider(provider);
      } else {
        await FirebaseAuth.instance.signInWithProvider(provider);
      }
    }
    await syncLocalProgressToAccount();
  }

  Future<void> _linkOrSignIn(AuthCredential credential) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      await FirebaseAuth.instance.signInWithCredential(credential);
    } else {
      final providerId = credential.providerId;
      if (user.providerData.any(
        (provider) => provider.providerId == providerId,
      )) {
        await syncLocalProgressToAccount();
        return;
      }
      await user.linkWithCredential(credential);
    }
    await syncLocalProgressToAccount();
  }

  Future<void> _createEmailAccount(String email, String password) async {
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.isAnonymous) {
      await user.linkWithCredential(credential);
    } else if (user == null) {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } else {
      await FirebaseAuth.instance.signInWithCredential(credential);
    }
    await syncLocalProgressToAccount();
  }

  Future<void> _signInWithCredential(
    AuthCredential credential, {
    bool requireVerifiedEmail = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.isAnonymous) {
      await FirebaseAuth.instance.signInWithCredential(credential);
    } else if (user == null) {
      await FirebaseAuth.instance.signInWithCredential(credential);
    } else {
      await FirebaseAuth.instance.signInWithCredential(credential);
    }
    final signedInUser = FirebaseAuth.instance.currentUser;
    if (requireVerifiedEmail && signedInUser?.emailVerified == false) {
      throw FirebaseAuthException(
        code: 'email-not-verified',
        message: 'Verify your email before signing in.',
      );
    }
    await syncLocalProgressToAccount();
  }

  Future<void> linkEmailPassword(String email, String password) async {
    await _linkOrSignIn(
      EmailAuthProvider.credential(email: email.trim(), password: password),
    );
  }

  Future<void> linkProvider(String providerId) async {
    if (providerId == 'apple.com') {
      await signInWithApple();
      return;
    }
    final provider = switch (providerId) {
      'google.com' => GoogleAuthProvider(),
      'facebook.com' => FacebookAuthProvider(),
      'github.com' => GithubAuthProvider(),
      'microsoft.com' => OAuthProvider('microsoft.com'),
      'twitter.com' => OAuthProvider('twitter.com'),
      'yahoo.com' => OAuthProvider('yahoo.com'),
      'apple.com' => AppleAuthProvider(),
      _ => null,
    };
    if (provider == null) {
      throw FirebaseAuthException(
        code: 'unsupported-provider',
        message: 'This sign-in method is not supported.',
      );
    }
    await _signInWithAuthProvider(provider);
  }

  Future<Set<String>> loadEnabledSignInProviders() async {
    const cacheKey = 'cached_enabled_sign_in_providers';
    final preferences = await SharedPreferences.getInstance();
    if (Firebase.apps.isEmpty) {
      return preferences.getStringList(cacheKey)?.toSet() ?? const {};
    }
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('config')
          .doc('authProviders')
          .get();
      final enabled = snapshot.data()?['enabled'];
      if (enabled is! List) {
        throw const FormatException('Invalid provider configuration');
      }
      final result = enabled.map((value) => value.toString()).toSet();
      await preferences.setStringList(cacheKey, result.toList());
      return result;
    } catch (_) {
      return preferences.getStringList(cacheKey)?.toSet() ?? const {};
    }
  }

  Future<void> sendEmailVerification() async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Email verification is unavailable while offline.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Sign in before requesting an email verification link.',
      );
    }
    if (user.emailVerified) return;
    await user.sendEmailVerification();
  }

  Future<bool> reloadEmailVerification() async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Email verification status is unavailable while offline.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-current-user',
        message: 'Sign in before checking email verification.',
      );
    }
    await user.reload();
    return FirebaseAuth.instance.currentUser?.emailVerified ?? false;
  }

  Future<void> reauthenticateWithPassword(String email, String password) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-current-user');
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email.trim(), password: password),
    );
  }

  Future<void> reauthenticateWithProvider(String providerId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'no-current-user');
    }

    if (providerId == 'google.com' && !kIsWeb) {
      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Google did not return an ID token.',
        );
      }
      await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      return;
    }

    if (providerId == 'apple.com') {
      final rawNonce = _createNonce();
      final nonce = sha256.convert(utf8.encode(rawNonce)).toString();
      const appleServiceId = String.fromEnvironment('APPLE_SERVICE_ID');
      const appleRedirectUri = String.fromEnvironment('APPLE_REDIRECT_URI');
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
        webAuthenticationOptions: appleServiceId.isEmpty
            ? null
            : WebAuthenticationOptions(
                clientId: appleServiceId,
                redirectUri: appleRedirectUri.isEmpty
                    ? Uri.parse('https://invalid.apple.redirect')
                    : Uri.parse(appleRedirectUri),
              ),
      );
      if (credential.identityToken == null) {
        throw FirebaseAuthException(
          code: 'missing-id-token',
          message: 'Apple did not return an ID token.',
        );
      }
      await user.reauthenticateWithCredential(
        OAuthProvider(
          'apple.com',
        ).credential(idToken: credential.identityToken, rawNonce: rawNonce),
      );
      return;
    }

    final provider = switch (providerId) {
      'google.com' => GoogleAuthProvider(),
      'facebook.com' => FacebookAuthProvider(),
      'github.com' => GithubAuthProvider(),
      'microsoft.com' => OAuthProvider('microsoft.com'),
      'twitter.com' => OAuthProvider('twitter.com'),
      'yahoo.com' => OAuthProvider('yahoo.com'),
      _ => null,
    };
    if (provider == null) {
      throw FirebaseAuthException(
        code: 'unsupported-provider',
        message: 'This sign-in method is not supported.',
      );
    }
    await user.reauthenticateWithProvider(provider);
  }

  Future<void> updateProfile({required String displayName}) async {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.updateDisplayName(displayName.trim());
  }

  List<String> linkedProviderIds() {
    if (Firebase.apps.isEmpty) return const [];
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const [];
    return user.providerData
        .map((provider) => provider.providerId)
        .toList(growable: false);
  }

  Future<void> unlinkProvider(String providerId) async {
    final operation = _unlinkQueue.then((_) async {
      final user = Firebase.apps.isEmpty
          ? null
          : FirebaseAuth.instance.currentUser;
      if (user == null) return;
      if (user.providerData.length <= 1) {
        throw FirebaseAuthException(
          code: 'last-provider',
          message: 'Keep at least one sign-in method linked.',
        );
      }
      await user.unlink(providerId);
    });
    _unlinkQueue = operation.catchError((_) {});
    await operation;
  }

  Future<void> syncLocalProgressToAccount() async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final preferences = await SharedPreferences.getInstance();
    try {
      final cloudProgress = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('progress')
          .get();
      for (final document in cloudProgress.docs) {
        final data = document.data();
        if (data['rawKey'] is String && data.containsKey('rawValue')) {
          final rawKey = data['rawKey'] as String;
          if (!preferences.containsKey(rawKey)) {
            final rawValue = data['rawValue'];
            if (rawValue is bool) await preferences.setBool(rawKey, rawValue);
            if (rawValue is int) await preferences.setInt(rawKey, rawValue);
            if (rawValue is double) {
              await preferences.setDouble(rawKey, rawValue);
            }
            if (rawValue is String) {
              await preferences.setString(rawKey, rawValue);
            }
            if (rawValue is List) {
              await preferences.setStringList(rawKey, rawValue.cast<String>());
            }
          }
        }
      }
    } catch (_) {}
    final keys = preferences.getKeys().where(
      (key) =>
          key.startsWith('progress_') ||
          key.startsWith('preference_') ||
          key.startsWith('gridset_') ||
          key.startsWith('skystrike_') ||
          key.startsWith('snake_') ||
          key.startsWith('consent_'),
    );
    final batch = FirebaseFirestore.instance.batch();
    for (final key in keys) {
      if (key.startsWith('progress_')) {
        final gameId = key.substring('progress_'.length);
        final progress = _decodeProgress(preferences.getString(key)!);
        final reference = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .doc(gameId);
        final existing = await reference.get();
        if (!existing.exists) {
          batch.set(reference, {
            ...progress,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      } else if (key.startsWith('preference_')) {
        final preferenceKey = key.substring('preference_'.length);
        final reference = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('preferences')
            .doc('values');
        final existing = await reference.get();
        final cloudValues = existing.data();
        if (cloudValues == null || !cloudValues.containsKey(preferenceKey)) {
          batch.set(reference, {
            preferenceKey: preferences.get(key),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      } else {
        final reference = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .doc('raw_${key.replaceAll('/', '_')}');
        final existing = await reference.get();
        if (!existing.exists) {
          final value = preferences.get(key);
          if (value != null) {
            batch.set(reference, {
              'rawKey': key,
              'rawValue': value,
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
        }
      }
    }
    await batch.commit();
  }

  Future<void> deleteAccountAndLocalProgress() async {
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final batch = FirebaseFirestore.instance.batch();
        final progress = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .get();
        for (final document in progress.docs) {
          batch.delete(document.reference);
        }
        final preferenceDocuments = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('preferences')
            .get();
        for (final document in preferenceDocuments.docs) {
          batch.delete(document.reference);
        }
        final leaderboardEntries = await FirebaseFirestore.instance
            .collectionGroup('entries')
            .where('uid', isEqualTo: user.uid)
            .get();
        for (final document in leaderboardEntries.docs) {
          batch.delete(document.reference);
        }
        batch.delete(
          FirebaseFirestore.instance.collection('users').doc(user.uid),
        );
        await batch.commit();
        await user.delete();
      }
    }
    final preferences = await SharedPreferences.getInstance();
    final keys = preferences
        .getKeys()
        .where(
          (key) =>
              key.startsWith('progress_') ||
              key.startsWith('preference_') ||
              key.startsWith('gridset_') ||
              key.startsWith('skystrike_') ||
              key.startsWith('snake_'),
        )
        .toList();
    for (final key in keys) {
      await preferences.remove(key);
    }
    await ensureInitialized();
  }

  String _createNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _encodeProgress(Map<String, dynamic> progress) {
    return jsonEncode(progress);
  }

  Map<String, dynamic> _decodeProgress(String encoded) {
    return Map<String, dynamic>.from(jsonDecode(encoded) as Map);
  }
}
