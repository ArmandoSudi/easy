import 'package:easy/src/features/auth/domain/otp_challenge.dart';

abstract class AuthRepository {
  Future<OtpChallenge> requestOtp(String phoneNumber);
  Future<bool> verifyOtp({
    required String verificationId,
    required String code,
  });
}
