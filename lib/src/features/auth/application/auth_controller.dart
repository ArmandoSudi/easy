import 'package:easy/src/features/auth/data/fake_auth_repository.dart';
import 'package:easy/src/features/auth/domain/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

class AuthController extends AsyncNotifier<AuthState> {
  @override
  Future<AuthState> build() async => const AuthState.signedOut();

  Future<void> sendOtp(String phoneNumber) async {
    final repository = ref.read(authRepositoryProvider);
    state = const AsyncLoading<AuthState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final challenge = await repository.requestOtp(phoneNumber);
      return AuthState.codeSent(
        phoneNumber: phoneNumber,
        verificationId: challenge.verificationId,
        debugOtpCode: challenge.code,
      );
    });
  }

  Future<void> verifyOtp(String code) async {
    final current = state.valueOrNull;
    if (current == null || current.stage != AuthStage.codeSent) {
      throw StateError('Aucun code OTP en attente.');
    }

    state = const AsyncLoading<AuthState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      final isValid = await repository.verifyOtp(
        verificationId: current.verificationId!,
        code: code,
      );
      if (!isValid) {
        throw StateError('Code OTP invalide.');
      }
      return AuthState.authenticated(
        accountId: current.phoneNumber!,
        phoneNumber: current.phoneNumber,
      );
    });
  }

  void backToPhoneInput() {
    state = const AsyncData(AuthState.signedOut());
  }

  void signOut() {
    state = const AsyncData(AuthState.signedOut());
  }
}
