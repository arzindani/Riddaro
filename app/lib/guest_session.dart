import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
      (key) => key.startsWith('progress_'),
    );
    final batch = FirebaseFirestore.instance.batch();
    for (final key in keys) {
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
