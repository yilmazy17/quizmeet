import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/phone_verification_outcome.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_flow_event.dart';
import 'auth_flow_state.dart';

/// Drives the Landing -> {Create Account, Sign In} branching flow from
/// `auth-flow-spec.md`. Its only job is getting from "nobody signed in" to
/// "a real, non-orphan sign-in landed" (`isComplete`) — it never navigates
/// anywhere itself; `AppGateCubit`'s redirect (reacting to the *global*
/// `AuthBloc`) takes over once that happens, first to `/link-accounts` (for
/// freshly-created phone accounts) then `/onboarding`.
class AuthFlowBloc extends Bloc<AuthFlowEvent, AuthFlowState> {
  AuthFlowBloc(this._repository) : super(const AuthFlowState()) {
    on<AuthFlowCreateAccountTapped>(_onCreateAccountTapped);
    on<AuthFlowSignInTapped>(_onSignInTapped);
    on<AuthFlowBackRequested>(_onBackRequested);
    on<AuthFlowPhoneSignInTapped>(_onPhoneSignInTapped);
    on<AuthFlowPhoneNumberChanged>(_onPhoneNumberChanged);
    on<AuthFlowSendCodeRequested>(_onSendCodeRequested);
    on<AuthFlowOtpCodeChanged>(_onOtpCodeChanged);
    on<AuthFlowVerifyCodeRequested>(_onVerifyCodeRequested);
    on<AuthFlowGoogleSignInRequested>(_onGoogleSignInRequested);
    on<AuthFlowAppleSignInRequested>(_onAppleSignInRequested);
    on<AuthFlowAccountCreationConfirmed>(_onAccountCreationConfirmed);
    on<AuthFlowAccountCreationDeclined>(_onAccountCreationDeclined);
  }

  final AuthRepository _repository;

  void _onCreateAccountTapped(AuthFlowCreateAccountTapped event, Emitter<AuthFlowState> emit) {
    emit(state.copyWith(step: AuthFlowStep.createPhoneEntry, clearActionFailure: true));
  }

  void _onSignInTapped(AuthFlowSignInTapped event, Emitter<AuthFlowState> emit) {
    emit(state.copyWith(step: AuthFlowStep.signInChoice, clearActionFailure: true));
  }

  void _onPhoneSignInTapped(AuthFlowPhoneSignInTapped event, Emitter<AuthFlowState> emit) {
    emit(state.copyWith(step: AuthFlowStep.signInPhoneEntry, clearActionFailure: true));
  }

  void _onBackRequested(AuthFlowBackRequested event, Emitter<AuthFlowState> emit) {
    switch (state.step) {
      case AuthFlowStep.landing:
        return;
      case AuthFlowStep.createPhoneEntry:
      case AuthFlowStep.signInChoice:
        emit(state.copyWith(step: AuthFlowStep.landing, clearActionFailure: true));
      case AuthFlowStep.createOtpEntry:
        emit(state.copyWith(step: AuthFlowStep.createPhoneEntry, clearActionFailure: true));
      case AuthFlowStep.signInPhoneEntry:
        emit(state.copyWith(step: AuthFlowStep.signInChoice, clearActionFailure: true));
      case AuthFlowStep.signInOtpEntry:
        emit(state.copyWith(step: AuthFlowStep.signInPhoneEntry, clearActionFailure: true));
    }
  }

  void _onPhoneNumberChanged(AuthFlowPhoneNumberChanged event, Emitter<AuthFlowState> emit) {
    emit(state.copyWith(phoneNumber: event.phoneNumber));
  }

  void _onOtpCodeChanged(AuthFlowOtpCodeChanged event, Emitter<AuthFlowState> emit) {
    emit(state.copyWith(otpCode: event.otpCode));
  }

  Future<void> _onSendCodeRequested(AuthFlowSendCodeRequested event, Emitter<AuthFlowState> emit) async {
    if (!state.canSendCode) return;
    emit(state.copyWith(isSubmitting: true, clearActionFailure: true));
    final result = await _repository.sendPhoneCode(state.phoneNumber.trim());
    result.when(
      ok: (_) => emit(state.copyWith(
        isSubmitting: false,
        otpCode: '',
        step: state.step == AuthFlowStep.createPhoneEntry ? AuthFlowStep.createOtpEntry : AuthFlowStep.signInOtpEntry,
      )),
      err: (failure) => emit(state.copyWith(isSubmitting: false, actionFailure: failure)),
    );
  }

  Future<void> _onVerifyCodeRequested(AuthFlowVerifyCodeRequested event, Emitter<AuthFlowState> emit) async {
    if (!state.canVerifyCode) return;
    emit(state.copyWith(isSubmitting: true, clearActionFailure: true));
    final result = await _repository.verifyPhoneCode(state.otpCode.trim());
    await result.when(
      ok: (outcome) => _handlePhoneVerified(outcome, emit),
      err: (failure) async => emit(state.copyWith(isSubmitting: false, actionFailure: failure)),
    );
  }

  Future<void> _handlePhoneVerified(PhoneVerificationOutcome outcome, Emitter<AuthFlowState> emit) async {
    final isCreateFlow = state.step == AuthFlowStep.createOtpEntry;

    if (isCreateFlow) {
      if (!outcome.isNewUser) {
        // Someone already has an account with this number — Create Account
        // must never silently sign into it.
        await _repository.signOut();
        emit(state.copyWith(
          isSubmitting: false,
          step: AuthFlowStep.signInChoice,
          actionFailure: const BusinessRuleFailure('phone-account-exists'),
        ));
        return;
      }
      // Genuinely new account — real sign-in has landed.
      _repository.confirmPhoneSignIn();
      emit(state.copyWith(isSubmitting: false, isComplete: true));
      return;
    }

    // Sign In flow.
    if (!outcome.isNewUser) {
      _repository.confirmPhoneSignIn();
      emit(state.copyWith(isSubmitting: false, isComplete: true));
      return;
    }
    // No account exists for this number. Firebase already created+signed
    // into one as a side effect of verifying (unavoidable) — sign back out
    // immediately so the global auth stream never sees it, while the
    // repository keeps holding the credential in case the user confirms.
    await _repository.signOut();
    emit(state.copyWith(isSubmitting: false, promptAccountCreation: true));
  }

  Future<void> _onGoogleSignInRequested(AuthFlowGoogleSignInRequested event, Emitter<AuthFlowState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearActionFailure: true));
    final result = await _repository.signInWithGoogle();
    result.when(
      ok: (_) => emit(state.copyWith(isSubmitting: false, isComplete: true)),
      err: (failure) => emit(state.copyWith(
        isSubmitting: false,
        actionFailure: failure,
        step: _isOrphanFailure(failure) ? AuthFlowStep.signInPhoneEntry : state.step,
      )),
    );
  }

  Future<void> _onAppleSignInRequested(AuthFlowAppleSignInRequested event, Emitter<AuthFlowState> emit) async {
    emit(state.copyWith(isSubmitting: true, clearActionFailure: true));
    final result = await _repository.signInWithApple();
    result.when(
      ok: (_) => emit(state.copyWith(isSubmitting: false, isComplete: true)),
      err: (failure) => emit(state.copyWith(
        isSubmitting: false,
        actionFailure: failure,
        step: _isOrphanFailure(failure) ? AuthFlowStep.signInPhoneEntry : state.step,
      )),
    );
  }

  bool _isOrphanFailure(Failure failure) => failure is BusinessRuleFailure && failure.code == 'orphan-oauth-account';

  Future<void> _onAccountCreationConfirmed(
    AuthFlowAccountCreationConfirmed event,
    Emitter<AuthFlowState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, promptAccountCreation: false, clearActionFailure: true));
    final result = await _repository.retryHeldPhoneCredential();
    result.when(
      ok: (_) {
        _repository.confirmPhoneSignIn();
        emit(state.copyWith(isSubmitting: false, isComplete: true));
      },
      err: (failure) => emit(state.copyWith(
        isSubmitting: false,
        actionFailure: failure,
        step: AuthFlowStep.signInChoice,
      )),
    );
  }

  void _onAccountCreationDeclined(AuthFlowAccountCreationDeclined event, Emitter<AuthFlowState> emit) {
    _repository.discardHeldPhoneCredential();
    emit(state.copyWith(promptAccountCreation: false, step: AuthFlowStep.signInChoice));
  }
}
