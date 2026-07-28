import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched once at app boot to start listening to auth state.
class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Internal: fired whenever the underlying auth stream emits.
class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);
  final AppUser? user;

  @override
  List<Object?> get props => [user];
}

class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

class AuthAppleSignInRequested extends AuthEvent {
  const AuthAppleSignInRequested();
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
