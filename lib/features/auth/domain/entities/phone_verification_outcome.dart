import 'package:equatable/equatable.dart';

import 'app_user.dart';

/// Result of a successful phone-credential sign-in. [isNewUser] is the
/// signal the flow branches on (per `auth-flow-spec.md`): whether this
/// phone number already had an account before this call. The repository
/// reports this without deciding what to do about it — that's the calling
/// bloc's job, since "new" means different things in the Create Account
/// flow (proceed) vs. the Sign In flow (offer to create one).
class PhoneVerificationOutcome extends Equatable {
  const PhoneVerificationOutcome({required this.user, required this.isNewUser});

  final AppUser user;
  final bool isNewUser;

  @override
  List<Object?> get props => [user, isNewUser];
}
