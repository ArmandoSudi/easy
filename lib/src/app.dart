import 'package:easy/src/features/auth/application/auth_controller.dart';
import 'package:easy/src/features/auth/domain/auth_state.dart';
import 'package:easy/src/features/auth/presentation/sign_in_screen.dart';
import 'package:easy/src/features/home/presentation/home_dashboard_screen.dart';
import 'package:easy/src/features/profiles/application/profile_controller.dart';
import 'package:easy/src/features/profiles/presentation/profile_picker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EasyExetatApp extends StatelessWidget {
  const EasyExetatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Easy Exetat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D7AFC)),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authControllerProvider);
    if (authAsync.isLoading && !authAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (authAsync.hasError) {
      return Scaffold(
        body: Center(child: Text(authAsync.error.toString())),
      );
    }

    final authState = authAsync.valueOrNull ?? const AuthState.signedOut();
    if (authState.stage != AuthStage.authenticated) {
      return const SignInScreen();
    }

    final profileAsync = ref.watch(profileControllerProvider);
    if (profileAsync.isLoading && !profileAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final profileSession = profileAsync.valueOrNull;
    if (profileSession == null || profileSession.selectedProfileId == null) {
      return const ProfilePickerScreen();
    }

    return const HomeDashboardScreen();
  }
}
