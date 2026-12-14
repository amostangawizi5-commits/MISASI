import 'package:flutter/material.dart';

import '../../../main.dart' as app;

/// Feature entry point for the existing multi-step registration experience.
class RegisterPage extends app.RegisterPage {
  const RegisterPage({super.key});
}

Future<void> showRegisterSheet(BuildContext context) =>
    app.showRegisterSheet(context);
