import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';

enum AuthFlowStep { landing, createPhoneEntry, createOtpEntry, signInChoice, signInPhoneEntry, signInOtpEntry }

class AuthFlowState extends Equatable {
  const AuthFlowState({
    this.step = AuthFlowStep.landing,
    this.phoneNumber = '',
    this.otpCode = '',
    this.isSubmitting = false,
    this.actionFailure,
    this.promptAccountCreation = false,
    this.isComplete = false,
  });

  final AuthFlowStep step;
  final String phoneNumber;
  final String otpCode;

  /// True while a send-code/verify-code/Google/Apple request is in flight.
  final bool isSubmitting;

  /// One-shot; the page shows it once (snackbar) then clears it.
  final Failure? actionFailure;

  /// True right after a Sign In phone verification comes back
  /// `isNewUser == true` — the page should show the "no account found for
  /// this number, want to create one?" dialog.
  final bool promptAccountCreation;

  /// True once a real, non-orphan sign-in has landed. The page doesn't
  /// navigate on this itself — `AppGateCubit`'s redirect (reacting to the
  /// *global* `AuthBloc`) takes it from here.
  final bool isComplete;

  bool get canSendCode => phoneNumber.trim().length >= 6;
  bool get canVerifyCode => otpCode.trim().length == 6;

  AuthFlowState copyWith({
    AuthFlowStep? step,
    String? phoneNumber,
    String? otpCode,
    bool? isSubmitting,
    Failure? actionFailure,
    bool clearActionFailure = false,
    bool? promptAccountCreation,
    bool? isComplete,
  }) {
    return AuthFlowState(
      step: step ?? this.step,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      otpCode: otpCode ?? this.otpCode,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      promptAccountCreation: promptAccountCreation ?? this.promptAccountCreation,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  List<Object?> get props => [
        step,
        phoneNumber,
        otpCode,
        isSubmitting,
        actionFailure,
        promptAccountCreation,
        isComplete,
      ];
}
