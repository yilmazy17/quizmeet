import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';

enum AuthStatus { initial, authenticating, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState._({required this.status, this.user, this.failure});

  const AuthState.initial() : this._(status: AuthStatus.initial);

  const AuthState.authenticating() : this._(status: AuthStatus.authenticating);

  const AuthState.authenticated(AppUser user) : this._(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated([Failure? failure])
      : this._(status: AuthStatus.unauthenticated, failure: failure);

  final AuthStatus status;
  final AppUser? user;

  /// Set only on the state transition immediately following a failed sign-in
  /// attempt, so the UI can show it once (e.g. via `BlocListener`).
  final Failure? failure;

  /// True while a Google/Apple sign-in attempt is in flight (used to drive
  /// the sign-in page's button loading state). Deliberately excludes
  /// [AuthStatus.initial] — that's the app-boot state the splash screen
  /// holds on, not a user-triggered action.
  bool get isAuthenticating => status == AuthStatus.authenticating;

  @override
  List<Object?> get props => [status, user, failure];
}
