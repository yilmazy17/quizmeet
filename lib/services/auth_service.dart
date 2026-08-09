import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Thin wrapper around the FirebaseAuth, GoogleSignIn and SignInWithApple
/// SDKs. `features/auth/data` depends on this and translates results/errors
/// into domain types; nothing outside this file and the auth data layer
/// should import these SDKs directly.
class AuthService {
  AuthService({fb_auth.FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance;

  final fb_auth.FirebaseAuth _firebaseAuth;
  bool _googleSignInInitialized = false;

  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SIGN_IN_SERVER_CLIENT_ID',
  );

  Stream<fb_auth.User?> authStateChanges() {
    return _firebaseAuth.authStateChanges();
  }

  fb_auth.User? get currentUser => _firebaseAuth.currentUser;

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_googleSignInInitialized) return;
    final serverClientId = defaultTargetPlatform == TargetPlatform.android
        ? _googleServerClientId
        : '';
    if (defaultTargetPlatform == TargetPlatform.android &&
        serverClientId.isEmpty) {
      throw StateError(
        'GOOGLE_SIGN_IN_SERVER_CLIENT_ID is required on Android.',
      );
    }
    await GoogleSignIn.instance.initialize(
      serverClientId: serverClientId.isEmpty ? null : serverClientId,
    );
    _googleSignInInitialized = true;
  }

  /// Triggers the native Google account picker and returns a credential —
  /// does not sign in with it. Split out from the old `signInWithGoogle` so
  /// callers can choose between [signInWithCredential] (fresh sign-in,
  /// checks `isNewUser`) and [linkWithCredential] (attach to the currently
  /// signed-in phone account) without duplicating the picker flow.
  Future<fb_auth.AuthCredential> getGoogleCredential() async {
    await _ensureGoogleSignInInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    return fb_auth.GoogleAuthProvider.credential(idToken: idToken);
  }

  /// Triggers the native Apple sign-in sheet and returns a credential plus
  /// whatever display name Apple provided (only ever returned on a user's
  /// very first authorization) — applying that name is the caller's job,
  /// once it knows whether it just signed in or linked.
  Future<(fb_auth.AuthCredential credential, String? displayName)>
  getAppleCredential() async {
    final rawNonce = _generateNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final oauthCredential = fb_auth.OAuthProvider(
      'apple.com',
    ).credential(idToken: appleCredential.identityToken, rawNonce: rawNonce);
    final fullName = [
      appleCredential.givenName,
      appleCredential.familyName,
    ].whereType<String>().join(' ').trim();
    return (oauthCredential, fullName.isEmpty ? null : fullName);
  }

  Future<fb_auth.UserCredential> signInWithCredential(
    fb_auth.AuthCredential credential,
  ) {
    return _firebaseAuth.signInWithCredential(credential);
  }

  Future<fb_auth.UserCredential> linkWithCredential(
    fb_auth.AuthCredential credential,
  ) {
    return _firebaseAuth.currentUser!.linkWithCredential(credential);
  }

  Future<fb_auth.User> unlinkProvider(String providerId) {
    return _firebaseAuth.currentUser!.unlink(providerId);
  }

  /// Refreshes the current user's cached data (display name, `providerData`,
  /// etc.) from the server — needed after `linkWithCredential`, since the
  /// `UserCredential.user` it returns doesn't reliably reflect the
  /// newly-linked provider in `providerData` without this.
  Future<void> reloadCurrentUser() async {
    await _firebaseAuth.currentUser?.reload();
  }

  /// Applies a display name to the current user if they don't already have
  /// one — used after Apple sign-in/linking, since Apple only ever hands
  /// back the user's name on their very first authorization.
  Future<void> applyDisplayNameIfMissing(String? displayName) async {
    final user = _firebaseAuth.currentUser;
    if (user == null || displayName == null || displayName.isEmpty) return;
    if (user.displayName == null || user.displayName!.isEmpty) {
      await user.updateDisplayName(displayName);
    }
  }

  /// Deletes the current Firebase user — used to clean up an orphan account
  /// Firebase auto-creates when `signInWithCredential`/phone verification
  /// turns out not to correspond to any intended account (see
  /// `auth-flow-spec.md`'s `isNewUser` handling).
  Future<void> deleteCurrentUser() async {
    await _firebaseAuth.currentUser?.delete();
  }

  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      if (_googleSignInInitialized) GoogleSignIn.instance.signOut(),
    ]);
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }
}
