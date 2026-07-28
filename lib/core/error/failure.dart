import 'package:equatable/equatable.dart';

/// Base type for domain-layer failures. Repository implementations catch
/// data-source exceptions (FirebaseException, etc.) and translate them into
/// one of these so BLoCs and UI never depend on Firebase types directly.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// No/insufficient network connectivity.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'network']);
}

/// Backend rejected the request for permission/rules reasons.
class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'permission-denied']);
}

/// The requested resource doesn't exist.
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'not-found']);
}

/// A Cloud Function rejected the request against a business rule (cooldown
/// still active, attempt limit reached, threshold logic, etc.) rather than
/// a plain infra error — carries the raw code so the UI can show a
/// specific, localized message.
class BusinessRuleFailure extends Failure {
  const BusinessRuleFailure(this.code, [super.message = 'business-rule']);

  final String code;

  @override
  List<Object?> get props => [message, code];
}

/// Anything else / unexpected.
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'unknown']);
}
