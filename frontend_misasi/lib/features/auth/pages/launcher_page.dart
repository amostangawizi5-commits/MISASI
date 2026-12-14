import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/mg2021_logo.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'onboarding_page.dart';
import 'role_router_page.dart';

class LauncherPage extends StatefulWidget {
  const LauncherPage({super.key});

  @override
  State<LauncherPage> createState() => _LauncherPageState();
}

class _LauncherPageState extends State<LauncherPage> {
  final authService = AuthService();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final sessionFuture = _loadSessionSafely();
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    final session = await sessionFuture;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => session == null
            ? const OnboardingPage()
            : RoleRouterPage(
                user: authUserFromSession(session),
                onLogout: _logout,
              ),
      ),
    );
  }

  Future<AuthSession?> _loadSessionSafely() async {
    try {
      return await authService.loadSession();
    } catch (error) {
      debugPrint('Startup session check skipped: $error');
      return null;
    }
  }

  Future<void> _logout() async {
    await authService.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: deepMaroon,
      body: Center(
        child: Image.asset(
          mg2021LauncherLogoAsset,
          width: 260,
          height: 260,
          fit: BoxFit.contain,
          semanticLabel: 'MG2021 Squad logo',
        ),
      ),
    );
  }
}
