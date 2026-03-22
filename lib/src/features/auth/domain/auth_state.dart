enum AuthStage { signedOut, codeSent, authenticated }

class AuthState {
  const AuthState({
    required this.stage,
    this.phoneNumber,
    this.verificationId,
    this.accountId,
    this.debugOtpCode,
  });

  const AuthState.signedOut() : this(stage: AuthStage.signedOut);

  const AuthState.codeSent({
    required String phoneNumber,
    required String verificationId,
    required String debugOtpCode,
  }) : this(
          stage: AuthStage.codeSent,
          phoneNumber: phoneNumber,
          verificationId: verificationId,
          debugOtpCode: debugOtpCode,
        );

  const AuthState.authenticated(
      {required String accountId, String? phoneNumber})
      : this(
          stage: AuthStage.authenticated,
          accountId: accountId,
          phoneNumber: phoneNumber,
        );

  final AuthStage stage;
  final String? phoneNumber;
  final String? verificationId;
  final String? accountId;
  final String? debugOtpCode;
}
