import 'dart:math';

import 'package:easy/src/features/auth/domain/auth_repository.dart';
import 'package:easy/src/features/auth/domain/otp_challenge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FakeAuthRepository();
});

class FakeAuthRepository implements AuthRepository {
  final Random _random = Random();
  final Map<String, String> _codesByVerificationId = <String, String>{};

  @override
  Future<OtpChallenge> requestOtp(String phoneNumber) async {
    final verificationId = DateTime.now().microsecondsSinceEpoch.toString();
    final code = (100000 + _random.nextInt(900000)).toString();
    _codesByVerificationId[verificationId] = code;
    return OtpChallenge(verificationId: verificationId, code: code);
  }

  @override
  Future<bool> verifyOtp({
    required String verificationId,
    required String code,
  }) async {
    final expected = _codesByVerificationId[verificationId];
    return expected != null && expected == code;
  }
}
