import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class GuestSession {
  GuestSession._();

  static final instance = GuestSession._();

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
    return snapshot.data();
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

    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('profile')
          .doc('preferences')
          .set({
            key: value,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    }
  }

  Future<Map<String, Object?>> loadPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    final values = <String, Object?>{};
    for (final key in preferences.getKeys()) {
      if (!key.startsWith('preference_')) continue;
      values[key.substring('preference_'.length)] = preferences.get(key);
    }
    return values;
  }

  Future<void> saveProfile(Map<String, Object?> profile) async {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('profile')
        .doc('data')
        .set({
          ...profile,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  Future<void> signInWithEmail(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Account sign-in is unavailable while offline.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    if (user != null && user.isAnonymous) {
      await user.linkWithCredential(credential);
    } else {
      await FirebaseAuth.instance.signInWithCredential(credential);
    }
    await syncLocalProgressToAccount();
  }

  Future<void> signInWithGoogle() async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Google sign-in is unavailable while offline.',
      );
    }
    final googleUser = await GoogleSignIn.instance.authenticate();
    final idToken = googleUser.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Google did not return an ID token.',
      );
    }
    await _linkOrSignIn(GoogleAuthProvider.credential(idToken: idToken));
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
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
      webAuthenticationOptions: appleServiceId.isEmpty
          ? null
          : WebAuthenticationOptions(
              clientId: appleServiceId,
              redirectUri: Uri.parse(
                '${Uri.base.scheme}://${Uri.base.host}${Uri.base.hasPort ? ':${Uri.base.port}' : ''}/',
              ),
            ),
    );
    final idToken = appleCredential.identityToken;
    if (idToken == null) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Apple did not return an ID token.',
      );
    }
    await _linkOrSignIn(
      OAuthProvider(
        'apple.com',
      ).credential(idToken: idToken, rawNonce: rawNonce),
    );
  }

  Future<void> _linkOrSignIn(AuthCredential credential) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.isAnonymous) {
      try {
        await user.linkWithCredential(credential);
      } on FirebaseAuthException catch (exception) {
        if (exception.code != 'credential-already-in-use') rethrow;
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } else {
      await FirebaseAuth.instance.signInWithCredential(credential);
    }
    await syncLocalProgressToAccount();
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

  Future<void> createAccount(String email, String password) async {
    if (Firebase.apps.isEmpty) {
      throw FirebaseAuthException(
        code: 'unavailable',
        message: 'Account creation is unavailable while offline.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.isAnonymous) {
      await user.linkWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } else {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    }
    await syncLocalProgressToAccount();
  }

  Future<void> syncLocalProgressToAccount() async {
    if (Firebase.apps.isEmpty) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final preferences = await SharedPreferences.getInstance();
    final keys = preferences.getKeys().where(
      (key) => key.startsWith('progress_') || key.startsWith('preference_'),
    );
    final batch = FirebaseFirestore.instance.batch();
    for (final key in keys) {
      if (key.startsWith('progress_')) {
        final gameId = key.substring('progress_'.length);
        final progress = _decodeProgress(preferences.getString(key)!);
        final ref = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .doc(gameId);
        batch.set(ref, {
          ...progress,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        final preferenceName = key.substring('preference_'.length);
        final ref = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('profile')
            .doc('preferences');
        batch.set(ref, {
          preferenceName: preferences.get(key),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
    await batch.commit();
  }

  Future<void> deleteAccountAndLocalProgress() async {
    if (Firebase.apps.isNotEmpty) {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final progress = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('progress')
            .get();
        final batch = FirebaseFirestore.instance.batch();
        for (final document in progress.docs) {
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
          (key) => key.startsWith('progress_') || key.startsWith('preference_'),
        )
        .toList();
    for (final key in keys) {
      await preferences.remove(key);
    }
    await ensureInitialized();
  }

  String _encodeProgress(Map<String, dynamic> progress) {
    return jsonEncode(progress);
  }

  Map<String, dynamic> _decodeProgress(String encoded) {
    return Map<String, dynamic>.from(jsonDecode(encoded) as Map);
  }
}
