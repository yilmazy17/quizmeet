/// Abstraction for phone-number OTP sign-in, per spec §2/§13: the provider
/// (Twilio vs. Firebase Phone Auth) hasn't been chosen yet, so this stays
/// inactive at launch. It's wired into DI now so a real implementation can
/// be dropped in later without touching call sites.
abstract class PhoneOtpService {
  Future<void> sendCode(String phoneNumber);

  Future<void> verifyCode({required String phoneNumber, required String smsCode});
}

class UnimplementedPhoneOtpService implements PhoneOtpService {
  const UnimplementedPhoneOtpService();

  @override
  Future<void> sendCode(String phoneNumber) {
    throw UnsupportedError('Phone OTP sign-in is not enabled yet.');
  }

  @override
  Future<void> verifyCode({required String phoneNumber, required String smsCode}) {
    throw UnsupportedError('Phone OTP sign-in is not enabled yet.');
  }
}
