import 'package:equatable/equatable.dart';

sealed class AuthFlowEvent extends Equatable {
  const AuthFlowEvent();

  @override
  List<Object?> get props => [];
}

class AuthFlowCreateAccountTapped extends AuthFlowEvent {
  const AuthFlowCreateAccountTapped();
}

class AuthFlowSignInTapped extends AuthFlowEvent {
  const AuthFlowSignInTapped();
}

class AuthFlowBackRequested extends AuthFlowEvent {
  const AuthFlowBackRequested();
}

/// "Continue with phone number" on the sign-in-choice screen.
class AuthFlowPhoneSignInTapped extends AuthFlowEvent {
  const AuthFlowPhoneSignInTapped();
}

class AuthFlowPhoneNumberChanged extends AuthFlowEvent {
  const AuthFlowPhoneNumberChanged(this.phoneNumber);
  final String phoneNumber;

  @override
  List<Object?> get props => [phoneNumber];
}

class AuthFlowSendCodeRequested extends AuthFlowEvent {
  const AuthFlowSendCodeRequested();
}

class AuthFlowOtpCodeChanged extends AuthFlowEvent {
  const AuthFlowOtpCodeChanged(this.otpCode);
  final String otpCode;

  @override
  List<Object?> get props => [otpCode];
}

class AuthFlowVerifyCodeRequested extends AuthFlowEvent {
  const AuthFlowVerifyCodeRequested();
}

class AuthFlowGoogleSignInRequested extends AuthFlowEvent {
  const AuthFlowGoogleSignInRequested();
}

class AuthFlowAppleSignInRequested extends AuthFlowEvent {
  const AuthFlowAppleSignInRequested();
}

/// "Yes" on the "no account found for this number, create one?" dialog.
class AuthFlowAccountCreationConfirmed extends AuthFlowEvent {
  const AuthFlowAccountCreationConfirmed();
}

/// "No" on the same dialog.
class AuthFlowAccountCreationDeclined extends AuthFlowEvent {
  const AuthFlowAccountCreationDeclined();
}
