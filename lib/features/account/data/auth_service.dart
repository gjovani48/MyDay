import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The signed-in person, as far as the app needs to know.
@immutable
class Account {
  const Account({required this.uid, required this.provider, this.displayName, this.photoUrl});

  final String uid;

  /// How they signed in: `google.com` (later `apple.com`, `facebook.com`).
  final String provider;
  final String? displayName;
  final String? photoUrl;

  @override
  bool operator ==(Object other) =>
      other is Account &&
      other.uid == uid &&
      other.provider == provider &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode => Object.hash(uid, provider, displayName, photoUrl);
}

/// What happened when the person was asked to confirm it's them.
enum IdentityCheck {
  confirmed,

  /// They backed out of Google's sheet.
  cancelled,

  /// They chose a different Google account from the one signed in.
  wrongAccount,
}

/// Signing in and out. The app uses this, never Firebase Auth directly, so
/// tests can swap in a fake.
abstract class AuthService {
  /// The current account, then every change. Null when signed out.
  Stream<Account?> watch();

  /// Shows Google's sign-in. Returns null if the person backs out.
  Future<Account?> signInWithGoogle();

  Future<void> signOut();

  /// Asks Google to confirm it's still them. Firebase only deletes an account
  /// that signed in moments ago, so this comes first.
  Future<IdentityCheck> confirmIdentity();

  /// Deletes the signed-in account (after [confirmIdentity]) and revokes
  /// MyDay's access to their Google account. Signs out.
  Future<void> deleteAccount();
}

/// Used when Firebase didn't start (for example in tests): always signed out.
class OfflineAuthService implements AuthService {
  const OfflineAuthService();

  @override
  Stream<Account?> watch() => Stream.value(null);

  @override
  Future<Account?> signInWithGoogle() =>
      Future.error(StateError('Firebase is not set up on this build'));

  @override
  Future<void> signOut() async {}

  @override
  Future<IdentityCheck> confirmIdentity() =>
      Future.error(StateError('Firebase is not set up on this build'));

  @override
  Future<void> deleteAccount() => Future.error(StateError('Firebase is not set up on this build'));
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({required this._iosClientId});

  final String? _iosClientId;
  final _auth = FirebaseAuth.instance;
  Future<void>? _googleReady;

  Future<void> _initGoogle() => _googleReady ??= GoogleSignIn.instance.initialize(
    clientId: defaultTargetPlatform == TargetPlatform.iOS ? _iosClientId : null,
  );

  @override
  Stream<Account?> watch() => _auth.userChanges().map(_account);

  @override
  Future<Account?> signInWithGoogle() async {
    await _initGoogle();
    final GoogleSignInAccount google;
    try {
      google = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
    final credential = GoogleAuthProvider.credential(idToken: google.authentication.idToken);
    final result = await _auth.signInWithCredential(credential);
    return _account(result.user);
  }

  @override
  Future<void> signOut() async {
    await _initGoogle();
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }

  @override
  Future<IdentityCheck> confirmIdentity() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    await _initGoogle();
    final GoogleSignInAccount google;
    try {
      google = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return IdentityCheck.cancelled;
      rethrow;
    }
    try {
      await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(idToken: google.authentication.idToken),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-mismatch') return IdentityCheck.wrongAccount;
      rethrow;
    }
    return IdentityCheck.confirmed;
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Not signed in');
    await user.delete();
    // The account is gone; revoking Google's link is a courtesy, so a
    // failure here doesn't matter.
    try {
      await GoogleSignIn.instance.disconnect();
    } catch (_) {}
  }

  static Account? _account(User? user) {
    if (user == null) return null;
    final provider = user.providerData.map((p) => p.providerId).firstOrNull ?? '';
    return Account(
      uid: user.uid,
      provider: provider,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }
}
