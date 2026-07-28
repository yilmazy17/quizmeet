import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../../../../core/error/failure.dart';
import '../../../../core/utils/result.dart';
import '../../../../services/auth_service.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._authService);

  final AuthService _authService;

  @override
  Stream<AppUser?> authStateChanges() {
    return _authService.authStateChanges().map(_toAppUser);
  }

  @override
  AppUser? get currentUser => _toAppUser(_authService.currentUser);

  @override
  Future<Result<AppUser>> signInWithGoogle() async {
    try {
      final user = await _authService.signInWithGoogle();
      return Ok(_toAppUser(user, fallback: AuthProviderType.google)!);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(UnknownFailure('google-sign-in-failed'));
    }
  }

  @override
  Future<Result<AppUser>> signInWithApple() async {
    try {
      final user = await _authService.signInWithApple();
      return Ok(_toAppUser(user, fallback: AuthProviderType.apple)!);
    } on fb_auth.FirebaseAuthException catch (e) {
      return Err(_mapFirebaseException(e));
    } catch (_) {
      return const Err(UnknownFailure('apple-sign-in-failed'));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _authService.signOut();
      return const Ok(null);
    } catch (_) {
      return const Err(UnknownFailure('sign-out-failed'));
    }
  }

  AppUser? _toAppUser(fb_auth.User? user, {AuthProviderType? fallback}) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      provider: fallback ?? _providerFromFirebaseUser(user),
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  AuthProviderType _providerFromFirebaseUser(fb_auth.User user) {
    final providerId = user.providerData.isNotEmpty ? user.providerData.first.providerId : null;
    return switch (providerId) {
      'apple.com' => AuthProviderType.apple,
      'phone' => AuthProviderType.phone,
      _ => AuthProviderType.google,
    };
  }

  Failure _mapFirebaseException(fb_auth.FirebaseAuthException e) {
    return switch (e.code) {
      'network-request-failed' => const NetworkFailure(),
      'account-exists-with-different-credential' => BusinessRuleFailure(e.code, e.message ?? e.code),
      'user-disabled' => const PermissionFailure('user-disabled'),
      _ => UnknownFailure(e.message ?? e.code),
    };
  }
}
