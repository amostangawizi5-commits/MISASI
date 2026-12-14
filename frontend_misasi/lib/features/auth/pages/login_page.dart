import '../../../main.dart' as app;

import 'package:flutter/material.dart';

Future<void> showLoginSheet(BuildContext context) =>
    app.showLoginSheet(context);

/// Feature entry point for the existing MISASI login experience.
class LoginPage extends app.LoginPage {
  const LoginPage({super.key});
}
