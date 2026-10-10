import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../../../../core/error/failure.dart';
import '../../../../core/error/friendly_error.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/phone_otp_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/phone_verification_outcome.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authService, this._phoneOtpService) {
    // Firebase's `authStateChanges()` fires the moment `signInWithCredential`
    // resolves internally — before this repository's own orphan/isNewUser
    // checks below ever run. Left unfiltered, the *global* `AuthBloc` (which
    // subscribes to this stream) would see a transient signed-in state and
    // route the app into onboarding before this repository gets a chance to
    // undo an orphan/not-found sign-in. Route every raw event through this
    // gate instead of exposing the raw stream directly.
    _authService.authStateChanges().listen((user) {
      if (_suppressAuthState) return;
      _emit(_toAppUser(user));
    });
  }

  final AuthService _authService;
  final PhoneOtpService _phoneOtpService;
  final _authStateController = StreamController<AppUser?>.broadcast();
  bool _suppressAuthState = false;

  // Broadcast streams don't replay past events to late subscribers — since
  // `AuthBloc` only starts listening once app boot reaches `AuthStarted`
  // (after this repository, and its constructor's Firebase subscription,
  // are already alive), it can otherwise miss the very first auth state
  // entirely and never emit again. [authStateChanges] seeds each new
  // listener with the last known (non-suppressed) value instead of relying
  // on the raw stream. `_hasEmittedOnce` distinguishes "don't know yet"
  // (Firebase hasn't reported anything, so don't seed at all — let the real
  // first event flow through live) from "confirmed signed out".
  AppUser? _lastEmittedUser;
  bool _hasEmittedOnce = false;

  void _emit(AppUser? user) {
    _lastEmittedUser = user;
    _hasEmittedOnce = true;
    _authStateController.add(user);
  }

  // In-flight phone verification session state (spec: "PhoneOTPService ...
  // aynı servis, iki farklı context'te çağrılıyor" — one session at a time
  // is all this app ever needs).
  String? _pendingVerificationId;
  fb_auth.PhoneAuthCredential? _pendingAutoCredential;
  fb_auth.PhoneAuthCredential? _heldCredential;

  @override
  Stream<AppUser?> authStateChanges() {
    final controller = StreamController<AppUser?>();
    if (_hasEmittedOnce) controller.add(_lastEmittedUser);
    final subscription = _authStateController.stream.listen(
      controller.add,
      onDone: controller.close,
    );
    controller.onCancel = subscription.cancel;
    return controller.stream;
  }

  @override
  AppUser? get currentUser => _toAppUser(_authService.currentUser);

  @override
  Future<Result<AppUser>> signInWithGoogle() async {
    _suppressAuthState = true;
    try {
      final credential = await _authService.getGoogleCredential();
      final userCredential = await _authService.signInWithCredential(
        credential,
      );
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        await _authService.deleteCurrentUser();
        await _authService.signOut();
        return const Err(BusinessRuleFailure('orphan-oauth-account'));
      }
      final appUser = _toAppUser(userCredential.user);
      _emit(appUser);
      return Ok(appUser!);
    } on fb_auth.FirebaseAuthException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'google-sign-in',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'google-sign-in-failed'));
    } finally {
      _suppressAuthState = false;
    }
  }

  @override
  Future<Result<AppUser>> signInWithApple() async {
    _suppressAuthState = true;
    try {
      final (credential, displayName) = await _authService.getAppleCredential();
      final userCredential = await _authService.signInWithCredential(
        credential,
      );
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        await _authService.deleteCurrentUser();
        await _authService.signOut();
        return const Err(BusinessRuleFailure('orphan-oauth-account'));
      }
      await _authService.applyDisplayNameIfMissing(displayName);
      final appUser = _toAppUser(userCredential.user);
      _emit(appUser);
      return Ok(appUser!);
    } on fb_auth.FirebaseAuthException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'apple-sign-in',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'apple-sign-in-failed'));
    } finally {
      _suppressAuthState = false;
    }
  }

  @override
  Future<Result<AppUser>> linkGoogleToCurrentUser() async {
    try {
      final credential = await _authService.getGoogleCredential();
      await _authService.linkWithCredential(credential);
      // `UserCredential.user` doesn't reliably reflect the newly-linked
      // provider in `providerData` right away — reload before reading it
      // back, otherwise the UI can't tell the link actually succeeded.
      await _authService.reloadCurrentUser();
      final appUser = _toAppUser(_authService.currentUser)!;
      _emit(appUser);
      return Ok(appUser);
    } on fb_auth.FirebaseAuthException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'link-google',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'link-google-failed'));
    }
  }

  @override
  Future<Result<AppUser>> linkAppleToCurrentUser() async {
    try {
      final (credential, displayName) = await _authService.getAppleCredential();
      await _authService.linkWithCredential(credential);
      await _authService.applyDisplayNameIfMissing(displayName);
      await _authService.reloadCurrentUser();
      final appUser = _toAppUser(_authService.currentUser)!;
      _emit(appUser);
      return Ok(appUser);
    } on fb_auth.FirebaseAuthException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'link-apple',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'link-apple-failed'));
    }
  }

  @override
  Future<Result<AppUser>> unlinkGoogleFromCurrentUser() =>
      _unlinkProvider(AuthProviderType.google, 'google.com');

  @override
  Future<Result<AppUser>> unlinkAppleFromCurrentUser() =>
      _unlinkProvider(AuthProviderType.apple, 'apple.com');

  Future<Result<AppUser>> _unlinkProvider(
    AuthProviderType provider,
    String providerId,
  ) async {
    final currentUser = _toAppUser(_authService.currentUser);
    if (currentUser == null) {
      return const Err(UnknownFailure('no-current-user'));
    }
    if (!currentUser.linkedProviders.contains(provider)) {
      return Ok(currentUser);
    }
    if (currentUser.linkedProviders.length <= 1) {
      return const Err(BusinessRuleFailure('cannot-unlink-last-provider'));
    }

    try {
      final firebaseUser = await _authService.unlinkProvider(providerId);
      final appUser = _toAppUser(firebaseUser)!;
      _emit(appUser);
      return Ok(appUser);
    } on fb_auth.FirebaseAuthException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'unlink-provider',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'unlink-provider-failed'));
    }
  }

  @override
  Future<Result<void>> sendPhoneCode(String phoneNumber) async {
    try {
      final sent = await _phoneOtpService.sendCode(phoneNumber);
      _pendingVerificationId = sent.verificationId;
      _pendingAutoCredential = sent.autoCredential;
      return const Ok(null);
    } on fb_auth.FirebaseAuthException catch (e, st) {
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'send-phone-code',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'send-phone-code-failed'));
    }
  }

  @override
  Future<Result<PhoneVerificationOutcome>> verifyPhoneCode(
    String smsCode,
  ) async {
    final autoCredential = _pendingAutoCredential;
    final verificationId = _pendingVerificationId;
    if (autoCredential == null && verificationId == null) {
      return const Err(UnknownFailure('no-pending-phone-verification'));
    }
    final credential =
        autoCredential ??
        _phoneOtpService.buildCredential(
          verificationId: verificationId!,
          smsCode: smsCode,
        );
    return _signInWithPhoneCredential(credential);
  }

  @override
  Future<Result<PhoneVerificationOutcome>> retryHeldPhoneCredential() async {
    final credential = _heldCredential;
    if (credential == null) {
      return const Err(UnknownFailure('no-held-phone-credential'));
    }
    return _signInWithPhoneCredential(credential);
  }

  @override
  void discardHeldPhoneCredential() {
    _heldCredential = null;
  }

  @override
  void confirmPhoneSignIn() {
    _suppressAuthState = false;
    _emit(_toAppUser(_authService.currentUser));
  }

  Future<Result<PhoneVerificationOutcome>> _signInWithPhoneCredential(
    fb_auth.PhoneAuthCredential credential,
  ) async {
    _heldCredential = credential;
    // Left suppressed on success — the caller (`AuthFlowBloc`) still needs
    // to inspect `isNewUser` and may sign back out before this should ever
    // become visible to the rest of the app; it calls [confirmPhoneSignIn]
    // once it decides to actually keep the session.
    _suppressAuthState = true;
    try {
      final userCredential = await _authService.signInWithCredential(
        credential,
      );
      final isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;
      return Ok(
        PhoneVerificationOutcome(
          user: _toAppUser(userCredential.user)!,
          isNewUser: isNewUser,
        ),
      );
    } on fb_auth.FirebaseAuthException catch (e, st) {
      _suppressAuthState = false;
      return Err(
        FriendlyError.from(
          e,
          st,
          context: 'phone-sign-in',
          fallback: _mapFirebaseException(e),
        ),
      );
    } catch (e, st) {
      _suppressAuthState = false;
      return Err(FriendlyError.from(e, st, context: 'phone-sign-in-failed'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _authService.signOut();
      return const Ok(null);
    } catch (e, st) {
      return Err(FriendlyError.from(e, st, context: 'sign-out-failed'));
    } finally {
      // Always clear suppression on sign-out, in case it was left set by an
      // in-flight phone/OAuth attempt that's now being abandoned — this is
      // the only path back to a re-usable state for the next attempt.
      _suppressAuthState = false;
    }
  }

  @override
  Future<bool> validateSession() async {
    try {
      await _authService.reloadCurrentUser();
      return true;
    } on fb_auth.FirebaseAuthException catch (e) {
      if (!_isAccountGoneCode(e.code)) return true;
      await signOut();
      return false;
    } catch (_) {
      // Anything else (e.g. offline) shouldn't sign the user out — this is
      // a background sanity check, not a hard requirement to proceed.
      return true;
    }
  }

  bool _isAccountGoneCode(String code) => switch (code) {
    'user-not-found' ||
    'user-disabled' ||
    'user-token-expired' ||
    'invalid-user-token' => true,
    _ => false,
  };

  AppUser? _toAppUser(fb_auth.User? user) {
    if (user == null) return null;
    final linkedProviders = user.providerData
        .map(_providerFromId)
        .whereType<AuthProviderType>()
        .toSet()
        .toList();
    return AppUser(
      uid: user.uid,
      provider: _primaryProvider(linkedProviders),
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      linkedProviders: linkedProviders,
    );
  }

  /// Membership-based, not positional — `providerData.first` isn't a
  /// reliable way to detect "is this a phone-anchored account" once
  /// accounts can have 2+ linked providers (see `auth-flow-spec.md`: phone
  /// is meant to durably remain the account's one true identity).
  AuthProviderType _primaryProvider(List<AuthProviderType> linkedProviders) {
    if (linkedProviders.contains(AuthProviderType.phone)) {
      return AuthProviderType.phone;
    }
    if (linkedProviders.contains(AuthProviderType.apple)) {
      return AuthProviderType.apple;
    }
    return AuthProviderType.google;
  }

  AuthProviderType? _providerFromId(fb_auth.UserInfo info) =>
      switch (info.providerId) {
        'phone' => AuthProviderType.phone,
        'apple.com' => AuthProviderType.apple,
        'google.com' => AuthProviderType.google,
        _ => null,
      };

  Failure _mapFirebaseException(fb_auth.FirebaseAuthException e) {
    return switch (e.code) {
      'network-request-failed' => const NetworkFailure(),
      'account-exists-with-different-credential' => BusinessRuleFailure(
        e.code,
        e.message ?? e.code,
      ),
      'user-disabled' => const PermissionFailure('user-disabled'),
      'invalid-phone-number' => BusinessRuleFailure(
        e.code,
        e.message ?? e.code,
      ),
      'too-many-requests' => BusinessRuleFailure(e.code, e.message ?? e.code),
      'quota-exceeded' => BusinessRuleFailure(e.code, e.message ?? e.code),
      'invalid-verification-code' => BusinessRuleFailure(
        e.code,
        e.message ?? e.code,
      ),
      'session-expired' => BusinessRuleFailure(e.code, e.message ?? e.code),
      'credential-already-in-use' => BusinessRuleFailure(
        e.code,
        e.message ?? e.code,
      ),
      'provider-already-linked' => BusinessRuleFailure(
        e.code,
        e.message ?? e.code,
      ),
      _ => UnknownFailure(e.message ?? e.code),
    };
  }
}
