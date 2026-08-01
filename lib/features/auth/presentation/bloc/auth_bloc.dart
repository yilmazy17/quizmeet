import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/purchases_service.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._authRepository, this._purchasesService) : super(const AuthState.initial()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  final AuthRepository _authRepository;
  final PurchasesService _purchasesService;
  StreamSubscription? _authSubscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    await _authSubscription?.cancel();
    _authSubscription = _authRepository.authStateChanges().listen((user) {
      add(AuthUserChanged(user));
    });
  }

  Future<void> _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) async {
    final user = event.user;
    if (user == null) {
      await _purchasesService.logOut();
      emit(const AuthState.unauthenticated());
      return;
    }
    // Firebase persists sign-in state on-device, so a user deleted directly
    // from the console still looks signed-in here until this backend round
    // trip runs (see AuthRepository.validateSession). If it comes back
    // false, `authStateChanges()` will emit null right after (from the
    // sign-out this triggers), landing on unauthenticated on its own — no
    // need to emit anything here for that case.
    final sessionValid = await _authRepository.validateSession();
    if (sessionValid) {
      // Aliases RevenueCat's subscriber to our own uid so purchase history
      // (isPremium/extraRetryCredits) follows the account, not the device.
      await _purchasesService.logIn(user.uid);
      emit(AuthState.authenticated(user));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut();
    // authStateChanges() emits null in response, which drives the state
    // transition back to unauthenticated via _onUserChanged.
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
