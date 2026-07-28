import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/auth/domain/entities/app_user.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart' as auth;
import 'features/onboarding/domain/repositories/onboarding_repository.dart';

enum AppGateStatus { bootstrapping, needsSignIn, needsOnboarding, ready }

class AppGateState extends Equatable {
  const AppGateState({this.status = AppGateStatus.bootstrapping, this.user});

  final AppGateStatus status;
  final AppUser? user;

  @override
  List<Object?> get props => [status, user];
}

/// App-composition-root cubit: combines [AuthBloc] (is anyone signed in?)
/// with [OnboardingRepository] (have they finished onboarding?) into a
/// single, router-friendly gate state. Kept out of both features — auth
/// shouldn't know about onboarding and vice versa — this is the one place
/// allowed to depend on both, the same way `routes.dart` is.
class AppGateCubit extends Cubit<AppGateState> {
  AppGateCubit(this._authBloc, this._onboardingRepository) : super(const AppGateState()) {
    _authSubscription = _authBloc.stream.listen(_handleAuthState);
    _handleAuthState(_authBloc.state);
  }

  final AuthBloc _authBloc;
  final OnboardingRepository _onboardingRepository;
  StreamSubscription<auth.AuthState>? _authSubscription;

  /// Re-checks onboarding status for the current user. Call after
  /// onboarding submits successfully so the router re-evaluates.
  Future<void> refresh() => _handleAuthState(_authBloc.state);

  Future<void> _handleAuthState(auth.AuthState authState) async {
    switch (authState.status) {
      case auth.AuthStatus.initial:
        emit(const AppGateState(status: AppGateStatus.bootstrapping));
      case auth.AuthStatus.unauthenticated:
        emit(const AppGateState(status: AppGateStatus.needsSignIn));
      case auth.AuthStatus.authenticating:
        return;
      case auth.AuthStatus.authenticated:
        final user = authState.user!;
        final result = await _onboardingRepository.checkOnboardingComplete(user.uid);
        result.when(
          ok: (complete) => emit(AppGateState(
            status: complete ? AppGateStatus.ready : AppGateStatus.needsOnboarding,
            user: user,
          )),
          // Fail open to onboarding rather than stranding the user on a
          // blank/broken "ready" screen if the status check itself failed.
          err: (_) => emit(AppGateState(status: AppGateStatus.needsOnboarding, user: user)),
        );
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
