import '../../../../core/utils/result.dart';
import '../entities/app_user.dart';
import '../entities/phone_verification_outcome.dart';

/// BLoCs depend only on this interface, never on FirebaseAuth/GoogleSignIn
/// directly, so auth can be tested and swapped without touching UI code.
abstract class AuthRepository {
  /// Emits the current user (or null when signed out) on every auth change.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  /// Per `auth-flow-spec.md`: only ever signs into an *existing*
  /// phone-anchored account. If this Google/Apple credential has never been
  /// linked to one, the orphan Firebase user it would otherwise create is
  /// deleted and signed out before returning
  /// `Err(BusinessRuleFailure('orphan-oauth-account'))`.
  Future<Result<AppUser>> signInWithGoogle();
  Future<Result<AppUser>> signInWithApple();

  /// Links a Google/Apple credential onto the currently signed-in (phone)
  /// user — used only by the post-account-creation "link accounts" screen,
  /// never as a way to create a new account.
  Future<Result<AppUser>> linkGoogleToCurrentUser();
  Future<Result<AppUser>> linkAppleToCurrentUser();
  Future<Result<AppUser>> unlinkGoogleFromCurrentUser();
  Future<Result<AppUser>> unlinkAppleFromCurrentUser();

  /// Sends an OTP to [phoneNumber]; the verification session is held
  /// internally until [verifyPhoneCode] is called.
  Future<Result<void>> sendPhoneCode(String phoneNumber);

  /// Verifies the code sent by the most recent [sendPhoneCode] call and
  /// signs in with it. The caller decides what `isNewUser` means for its
  /// flow (see `auth-flow-spec.md`) — this method just reports it.
  Future<Result<PhoneVerificationOutcome>> verifyPhoneCode(String smsCode);

  /// Re-attempts sign-in with the credential from the most recent
  /// [verifyPhoneCode] call, without requiring a new OTP — used when the
  /// Sign In flow discovers no account exists for a number and the user
  /// confirms they want to create one.
  Future<Result<PhoneVerificationOutcome>> retryHeldPhoneCredential();

  /// Confirms that the most recent [verifyPhoneCode]/[retryHeldPhoneCredential]
  /// result should actually be kept signed in — [authStateChanges] holds
  /// back phone sign-ins until this is called, since Firebase's
  /// verify-and-sign-in is atomic and the caller needs a chance to inspect
  /// `isNewUser` (and possibly undo it via [signOut]) before the rest of
  /// the app reacts to a sign-in that might get reverted a moment later.
  void confirmPhoneSignIn();

  /// Drops the credential held since the last [verifyPhoneCode] call — used
  /// when the user declines to create an account for an unrecognized phone
  /// number.
  void discardHeldPhoneCredential();

  Future<Result<void>> signOut();

  /// Confirms the current session is still valid on the *backend*, not
  /// just locally cached — Firebase persists sign-in state on-device, so a
  /// user deleted directly from the console still looks signed-in until
  /// something forces a round trip. Signs out and returns `false` if the
  /// account no longer exists or is disabled; returns `true` for anything
  /// else (including being offline — losing connectivity shouldn't sign
  /// anyone out).
  Future<bool> validateSession();
}
