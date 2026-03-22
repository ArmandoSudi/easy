import 'package:easy/src/features/auth/application/auth_controller.dart';
import 'package:easy/src/features/auth/domain/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<AuthState>>(authControllerProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    });

    final authAsync = ref.watch(authControllerProvider);
    final authState = authAsync.valueOrNull ?? const AuthState.signedOut();

    return Scaffold(
      appBar: AppBar(title: const Text('Easy Exetat - Connexion')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Bienvenue sur Easy Exetat',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Connectez-vous avec votre numero de telephone via OTP.',
                    ),
                    const SizedBox(height: 20),
                    if (authState.stage != AuthStage.codeSent) ...[
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Numero de telephone',
                          hintText: '+243...',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: authAsync.isLoading
                            ? null
                            : () {
                                final phone = _phoneController.text.trim();
                                if (phone.isEmpty) {
                                  return;
                                }
                                ref
                                    .read(authControllerProvider.notifier)
                                    .sendOtp(phone);
                              },
                        child: authAsync.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Envoyer le code OTP'),
                      ),
                    ] else ...[
                      Text(
                        'Code envoye au ${authState.phoneNumber}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Code de demonstration: ${authState.debugOtpCode}',
                        style: const TextStyle(color: Colors.orange),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Code OTP (4 ou 6 chiffres)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: authAsync.isLoading
                            ? null
                            : () {
                                final code = _otpController.text.trim();
                                if (code.isEmpty) {
                                  return;
                                }
                                ref
                                    .read(authControllerProvider.notifier)
                                    .verifyOtp(code);
                              },
                        child: authAsync.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Valider le code'),
                      ),
                      TextButton(
                        onPressed: authAsync.isLoading
                            ? null
                            : () {
                                ref
                                    .read(authControllerProvider.notifier)
                                    .backToPhoneInput();
                              },
                        child: const Text('Changer de numero'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
