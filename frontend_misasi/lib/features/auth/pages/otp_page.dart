import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../services/auth_service.dart';
import 'login_page.dart';
import 'role_router_page.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({
    required this.phone,
    this.password,
    this.devOtp,
    this.onVerified,
    super.key,
  });

  final String phone;
  final String? password;
  final String? devOtp;
  final VoidCallback? onVerified;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final code = TextEditingController();
  final authService = AuthService();
  bool loading = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  Future<void> verify() async {
    if (code.text.trim().length != 6) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Enter the 6-digit OTP.')));
      return;
    }
    setState(() => loading = true);
    try {
      await authService.verifyOtp(phone: widget.phone, code: code.text.trim());
      if (!mounted) return;
      if (widget.onVerified != null) {
        widget.onVerified!.call();
      } else if (widget.password != null && widget.password!.isNotEmpty) {
        final session = await authService.login(
          phoneOrUsername: widget.phone,
          password: widget.password!,
        );
        await authService.saveSession(session);
        if (!mounted) return;
        final navigator = Navigator.of(context, rootNavigator: true);
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => RoleRouterPage(
              user: authUserFromSession(session),
              onLogout: () async {
                await authService.clearSession();
                if (!navigator.mounted) return;
                navigator.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account verified successfully.')),
        );
      }
    } on AuthApiException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to verify OTP.')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(title: const Text('Verify account')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Card(
            color: appWhite,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: burgundy,
                    size: 48,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Enter verification code',
                    style: TextStyle(
                      color: deepMaroon,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'We sent an OTP to ${widget.phone}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: appDark, fontSize: 12),
                  ),
                  if (widget.devOtp != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Development OTP: ${widget.devOtp}',
                      style: const TextStyle(
                        color: gold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  TextField(
                    controller: code,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'OTP code',
                      prefixIcon: Icon(Icons.pin_outlined),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: loading ? null : verify,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: burgundy,
                        foregroundColor: appWhite,
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: appWhite,
                              ),
                            )
                          : const Text('Verify account'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
