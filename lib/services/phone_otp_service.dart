import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

/// Result of [PhoneOtpService.sendCode]. [autoCredential] is only ever set
/// on Android, when the SMS Retriever API auto-verifies the code before the
/// user types anything — `verificationCompleted` fires *instead of*
/// `codeSent` in that case, so callers must check for it rather than always
/// expecting a manual-entry step.
class PhoneCodeSent {
  const PhoneCodeSent({required this.verificationId, this.resendToken, this.autoCredential});

  final String verificationId;
  final int? resendToken;
  final fb_auth.PhoneAuthCredential? autoCredential;
}

/// Wraps Firebase's callback-based `verifyPhoneNumber` API, per spec's
/// `PhoneOTPService` abstraction — reused identically by both the Create
/// Account and Sign In flows (see `auth-flow-spec.md`), which differ only
/// in what they do with the resulting credential, not in how it's obtained.
abstract class PhoneOtpService {
  Future<PhoneCodeSent> sendCode(String phoneNumber);

  fb_auth.PhoneAuthCredential buildCredential({required String verificationId, required String smsCode});
}

class FirebasePhoneOtpService implements PhoneOtpService {
  FirebasePhoneOtpService({fb_auth.FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance;

  final fb_auth.FirebaseAuth _firebaseAuth;

  @override
  Future<PhoneCodeSent> sendCode(String phoneNumber) {
    final completer = Completer<PhoneCodeSent>();

    _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) {
        // Android instant/auto-verification: no code was ever typed, so
        // there's no `verificationId`/`smsCode` pair — hand back the
        // credential directly so the caller can sign in with it instead of
        // waiting on manual entry. Must still complete the future here,
        // otherwise a device that takes this path instead of `codeSent`
        // would leave the caller waiting forever.
        if (!completer.isCompleted) {
          completer.complete(PhoneCodeSent(verificationId: '', autoCredential: credential));
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      codeSent: (verificationId, resendToken) {
        if (!completer.isCompleted) {
          completer.complete(PhoneCodeSent(verificationId: verificationId, resendToken: resendToken));
        }
      },
      codeAutoRetrievalTimeout: (_) {
        // No-op: `codeSent` has already resolved the completer by this
        // point in the normal case; nothing to do if it hasn't (the user
        // just keeps typing the code manually).
      },
    );

    return completer.future;
  }

  @override
  fb_auth.PhoneAuthCredential buildCredential({required String verificationId, required String smsCode}) {
    return fb_auth.PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode);
  }
}
