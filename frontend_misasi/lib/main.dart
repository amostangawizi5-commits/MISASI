import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'features/auth/pages/launcher_page.dart';
import 'features/auth/pages/otp_page.dart';
import 'features/auth/pages/role_router_page.dart';
import 'features/auth/services/auth_service.dart';
import 'features/auth/models/auth_models.dart';
import 'shared/app_colors.dart';
import 'shared/app_localizations.dart';
import 'shared/app_theme.dart';
import 'shared/mg2021_logo.dart';

void main() => runApp(const MisasiApp());

const forest = misasiMaroonDark;
const green = misasiMaroon;
const red = misasiGold;
const inkSoft = misasiMuted;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _phonePattern = RegExp(r'^\+?[0-9]{9,15}$');

String loginErrorMessage(BuildContext context, AuthApiException error) {
  if (error.statusCode == 401) {
    return AppLocalizations.of(context).t('invalid_credentials');
  }
  return error.message;
}

String normalizePhone(String value) =>
    value.replaceAll(RegExp(r'[\s()-]'), '');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email address';
  return _emailPattern.hasMatch(email) ? null : 'Enter a valid email address';
}

String? validatePhone(String? value) {
  final phone = normalizePhone(value?.trim() ?? '');
  if (phone.isEmpty) return 'Enter your phone number';
  return _phonePattern.hasMatch(phone)
      ? null
      : 'Enter a valid phone number';
}

class MisasiApp extends StatelessWidget {
  const MisasiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'MG2021',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('sw')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: misasiTheme,
        home: const LauncherPage(),
      ),
    );
  }
}

Future<void> showLoginSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  enableDrag: false,
  useSafeArea: true,
  backgroundColor: appBackground,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (sheetContext) => SizedBox(
    height: MediaQuery.sizeOf(sheetContext).height * .5,
    child: Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: const _LoginBottomSheet(),
    ),
  ),
);

Future<void> showRegisterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      useSafeArea: true,
      backgroundColor: deepMaroon,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(sheetContext).height * .4,
        child: Stack(
          children: [
            const RegisterPage(),
            Positioned(
              top: 6,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_rounded, color: appDark),
                tooltip: 'Cancel',
              ),
            ),
          ],
        ),
      ),
    );

class _LoginBottomSheet extends StatefulWidget {
  const _LoginBottomSheet();

  @override
  State<_LoginBottomSheet> createState() => _LoginBottomSheetState();
}

class _LoginBottomSheetState extends State<_LoginBottomSheet> {
  final authService = AuthService();
  final formKey = GlobalKey<FormState>();
  final identifier = TextEditingController();
  final password = TextEditingController();
  bool remember = true;
  bool hidePassword = true;
  bool loading = false;
  bool passwordStep = false;

  @override
  void dispose() {
    identifier.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    try {
      final session = await authService.login(
        phoneOrUsername: normalizePhone(identifier.text.trim()),
        password: password.text,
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
    } on AuthApiException catch (error) {
      message(
        loginErrorMessage(context, error),
        backgroundColor: error.statusCode == 401 ? gold : null,
        textColor: error.statusCode == 401 ? deepMaroon : null,
      );
    } catch (_) {
      message('Unable to connect to MG2021 server.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void continueToPassword() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => passwordStep = true);
  }

  void message(String text, {Color? backgroundColor, Color? textColor}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          backgroundColor: backgroundColor,
          content: Text(text, style: TextStyle(color: textColor)),
        ),
      );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
    child: Column(
      children: [
        SizedBox(
          height: 34,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: softGold,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: appDark),
                  tooltip: 'Close',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        _LoginCard(
          formKey: formKey,
          identifier: identifier,
          password: password,
          remember: remember,
          hidePassword: hidePassword,
          loading: loading,
          passwordStep: passwordStep,
          onRemember: (value) => setState(() => remember = value),
          onHidePassword: () => setState(() => hidePassword = !hidePassword),
          onLogin: login,
          onContinue: continueToPassword,
          onChangeIdentifier: () => setState(() => passwordStep = false),
          onRegister: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (navigator.mounted) showRegisterSheet(navigator.context);
            });
          },
          onMessage: message,
        ),
      ],
    ),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final authService = AuthService();
  final formKey = GlobalKey<FormState>();
  final identifier = TextEditingController();
  final password = TextEditingController();
  bool remember = true;
  bool hidePassword = true;
  bool loading = false;
  bool passwordStep = false;

  @override
  void dispose() {
    identifier.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => loading = true);
    try {
      final session = await authService.login(
        phoneOrUsername: identifier.text.trim(),
        password: password.text,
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
    } on AuthApiException catch (error) {
      message(
        loginErrorMessage(context, error),
        backgroundColor: error.statusCode == 401 ? gold : null,
        textColor: error.statusCode == 401 ? deepMaroon : null,
      );
    } catch (_) {
      message('Unable to connect to MG2021 server.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void continueToPassword() {
    if (!(formKey.currentState?.validate() ?? false)) return;
    setState(() => passwordStep = true);
  }

  void message(String text, {Color? backgroundColor, Color? textColor}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          backgroundColor: backgroundColor,
          content: Text(text, style: TextStyle(color: textColor)),
        ),
      );

  @override
  Widget build(BuildContext context) => AuthShell(
    child: _LoginCard(
      formKey: formKey,
      identifier: identifier,
      password: password,
      remember: remember,
      hidePassword: hidePassword,
      loading: loading,
      passwordStep: passwordStep,
      onRemember: (value) => setState(() => remember = value),
      onHidePassword: () => setState(() => hidePassword = !hidePassword),
      onLogin: login,
      onContinue: continueToPassword,
      onChangeIdentifier: () => setState(() => passwordStep = false),
      onRegister: () =>
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const RegisterPage())),
      onMessage: message,
    ),
  );
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final authService = AuthService();
  final formKey = GlobalKey<FormState>();
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  int step = 0;
  bool? isLeader;
  String? role;
  bool hidePassword = true;
  bool loadingRoles = false;
  bool submitting = false;
  List<LeadershipRole> leadershipRoles = const [];

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    super.dispose();
  }

  String? requiredValue(String? value, String label) =>
      value == null || value.trim().isEmpty ? 'Enter your $label' : null;

  Future<void> selectLeader(bool? value) async {
    setState(() => isLeader = value);
    if (value != true || leadershipRoles.isNotEmpty || loadingRoles) return;
    setState(() => loadingRoles = true);
    try {
      leadershipRoles = await authService.fetchLeadershipRoles();
    } on AuthApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load leadership roles from server.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loadingRoles = false);
    }
  }

  Future<void> next() async {
    if (step == 0 && !(formKey.currentState?.validate() ?? false)) return;
    if (step == 2 && !(formKey.currentState?.validate() ?? false)) return;
    if (step == 1 && isLeader == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tell us if you are a leader.')),
      );
      return;
    }
    if (step == 2 && isLeader == true && role == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select your leadership role to continue.'),
        ),
      );
      return;
    }
    if (step < 2) {
      setState(() => step++);
      if (step == 2 && isLeader == true) await selectLeader(true);
    } else {
      setState(() => submitting = true);
      try {
        final result = await authService.register(
          fullName: '${firstName.text.trim()} ${lastName.text.trim()}'.trim(),
          phone: normalizePhone(phone.text),
          password: password.text,
          roleCode: isLeader == true ? role! : 'MEMBER',
        );
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => OtpPage(
              phone: result.phone,
              password: password.text,
              devOtp: result.devOtp,
            ),
          ),
        );
      } on AuthApiException catch (error) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      } catch (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to create account.')),
        );
      } finally {
        if (mounted) setState(() => submitting = false);
      }
    }
  }

  void back() {
    if (step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => step--);
    }
  }

  @override
  Widget build(BuildContext context) => AuthShell(
    child: Form(
      key: formKey,
      child: _RegisterCard(
        step: step,
        isLeader: isLeader,
        role: role,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
        hidePassword: hidePassword,
        loadingRoles: loadingRoles,
        leadershipRoles: leadershipRoles,
        submitting: submitting,
        onLeaderChanged: selectLeader,
        onRoleChanged: (value) => setState(() => role = value),
        onHidePassword: () => setState(() => hidePassword = !hidePassword),
        onBack: back,
        onNext: next,
        requiredValue: requiredValue,
      ),
    ),
  );
}

class AuthShell extends StatelessWidget {
  const AuthShell({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: deepMaroon,
    body: Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: .16,
            child: Image.asset(
              mg2021BackgroundAsset,
              fit: BoxFit.cover,
              cacheWidth: (MediaQuery.sizeOf(context).width * 2).round(),
              cacheHeight: (MediaQuery.sizeOf(context).height * 2).round(),
            ),
          ),
        ),
        const Positioned.fill(child: CustomPaint(painter: BackdropPainter())),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 690;
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth > 520 ? 30 : 18,
                    vertical: compact ? 18 : 26,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 470),
                    child: child,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.formKey,
    required this.identifier,
    required this.password,
    required this.remember,
    required this.hidePassword,
    required this.loading,
    required this.passwordStep,
    required this.onRemember,
    required this.onHidePassword,
    required this.onLogin,
    required this.onContinue,
    required this.onChangeIdentifier,
    required this.onRegister,
    required this.onMessage,
  });
  final GlobalKey<FormState> formKey;
  final TextEditingController identifier;
  final TextEditingController password;
  final bool remember;
  final bool hidePassword;
  final bool loading;
  final bool passwordStep;
  final ValueChanged<bool> onRemember;
  final VoidCallback onHidePassword;
  final VoidCallback onLogin;
  final VoidCallback onContinue;
  final VoidCallback onChangeIdentifier;
  final VoidCallback onRegister;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) => AuthCard(
    child: Form(
      key: formKey,
      child: Column(
        children: [
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context).t('welcome_back'),
            style: TextStyle(
              color: forest,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            passwordStep ? 'Enter your password' : 'Continue with your email',
            style: const TextStyle(
              color: misasiMuted,
              fontSize: 11,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 25),
          if (!passwordStep)
            TextFormField(
              controller: identifier,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Email or Phone Number',
                prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                return value.length >= 3
                    ? null
                    : 'Enter your email or phone number';
              },
            ),
          if (passwordStep) ...[
            const SizedBox(height: 17),
            TextFormField(
              controller: password,
              obscureText: hidePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => onLogin(),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                suffixIcon: IconButton(
                  onPressed: onHidePassword,
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                  ),
                ),
              ),
              validator: (v) => v == null || v.isEmpty
                  ? 'Enter your password'
                  : v.length < 8
                  ? 'Use at least 8 characters'
                  : null,
            ),
            Row(
              children: [
                SizedBox(
                  height: 34,
                  width: 34,
                  child: Checkbox(
                    value: remember,
                    onChanged: (v) => onRemember(v ?? false),
                    activeColor: green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
                const Text(
                  'Remember Me',
                  style: TextStyle(
                    color: misasiMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => onMessage('Password reset is coming soon.'),
                  style: TextButton.styleFrom(
                    foregroundColor: red,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: onChangeIdentifier,
              child: const Text('Change email'),
            ),
          ],
          const SizedBox(height: 15),
          PrimaryButton(
            label: passwordStep
                ? AppLocalizations.of(context).t('login')
                : AppLocalizations.of(context).t('continue'),
            loading: loading,
            onPressed: passwordStep ? onLogin : onContinue,
          ),
          const SizedBox(height: 19),
          const Text(
            'New to MG2021?',
            style: TextStyle(color: inkSoft, fontSize: 11),
          ),
          TextButton(
            onPressed: onRegister,
            style: TextButton.styleFrom(
              foregroundColor: green,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
            child: const Text(
              'Create an account',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RegisterCard extends StatelessWidget {
  const _RegisterCard({
    required this.step,
    required this.isLeader,
    required this.role,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
    required this.hidePassword,
    required this.loadingRoles,
    required this.leadershipRoles,
    required this.submitting,
    required this.onLeaderChanged,
    required this.onRoleChanged,
    required this.onHidePassword,
    required this.onBack,
    required this.onNext,
    required this.requiredValue,
  });
  final int step;
  final bool? isLeader;
  final String? role;
  final TextEditingController firstName, lastName, email, phone, password;
  final bool hidePassword;
  final bool loadingRoles;
  final List<LeadershipRole> leadershipRoles;
  final bool submitting;
  final ValueChanged<bool?> onLeaderChanged;
  final ValueChanged<String?> onRoleChanged;
  final VoidCallback onHidePassword, onBack, onNext;
  final String? Function(String?, String) requiredValue;

  @override
  Widget build(BuildContext context) => AuthCard(
    child: Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded, color: forest),
            ),
            const Spacer(),
            const Text(
              'CREATE ACCOUNT',
              style: TextStyle(
                color: green,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(width: 48),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          step == 0
              ? 'Join MG2021'
              : step == 1
              ? 'Your role in MG2021'
              : 'Almost there',
          style: const TextStyle(
            color: forest,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -.6,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          step == 0
              ? 'Create your account to get started'
              : step == 1
              ? 'Help us personalize your experience'
              : isLeader == true
              ? 'Choose the leadership position you hold'
              : 'Set a secure password for your account',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: inkSoft,
            fontSize: 11,
            letterSpacing: .5,
          ),
        ),
        const SizedBox(height: 19),
        StepIndicator(step: step),
        const SizedBox(height: 22),
        if (step == 0) ...[
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: firstName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'First name'),
                  validator: (v) => requiredValue(v, 'first name'),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: TextFormField(
                  controller: lastName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Last name'),
                  validator: (v) => requiredValue(v, 'last name'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email address',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 19),
            ),
            validator: validateEmail,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone number',
              prefixIcon: Icon(Icons.phone_outlined, size: 19),
            ),
            validator: validatePhone,
          ),
        ],
        if (step == 1) ...[
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Are you a leader?',
              style: TextStyle(
                color: forest,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select yes if you hold a leadership position in your group.',
              style: TextStyle(color: inkSoft, fontSize: 12),
            ),
          ),
          const SizedBox(height: 17),
          ChoiceCard(
            title: 'Yes, I am a leader',
            subtitle: 'I will select my leadership position next',
            icon: Icons.workspace_premium_outlined,
            selected: isLeader == true,
            onTap: () => onLeaderChanged(true),
          ),
          const SizedBox(height: 12),
          ChoiceCard(
            title: 'No, I am a member',
            subtitle: 'Continue with a regular member account',
            icon: Icons.person_outline_rounded,
            selected: isLeader == false,
            onTap: () => onLeaderChanged(false),
          ),
          const SizedBox(height: 12),
          if (isLeader == true)
            const InfoBanner(
              text: 'Leader accounts are reviewed by an admin before they are activated.',
            ),
        ],
        if (step == 2) ...[
          if (isLeader == true) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Select your position',
                style: TextStyle(
                  color: forest,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: const InputDecoration(
                labelText: 'Leadership position',
                prefixIcon: Icon(Icons.badge_outlined, size: 19),
              ),
              items: leadershipRoles
                  .map(
                    (item) => DropdownMenuItem(
                      value: item.code,
                      child: Text(item.name),
                    ),
                  )
                  .toList(),
              onChanged: onRoleChanged,
            ),
            const SizedBox(height: 14),
          ],
          if (step == 2) ...[
            TextFormField(
              controller: password,
              obscureText: hidePassword,
              decoration: InputDecoration(
                labelText: 'Create password',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                suffixIcon: IconButton(
                  onPressed: onHidePassword,
                  icon: Icon(
                    hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 19,
                  ),
                ),
              ),
              validator: (v) => v == null || v.length < 8
                  ? 'Use at least 8 characters'
                  : null,
            ),
            const SizedBox(height: 14),
            InfoBanner(
              text: isLeader == true
                  ? 'After registration, your leadership account will wait for admin approval.'
                  : 'Your member account will be ready as soon as registration is complete.',
            ),
          ],
        ],
        const SizedBox(height: 22),
        PrimaryButton(
          label: step == 2 ? 'Complete Registration' : 'Continue',
          loading: submitting || loadingRoles,
          onPressed: onNext,
        ),
        const SizedBox(height: 14),
        Text(
          'STEP ${step + 1} OF 3',
          style: const TextStyle(
            color: inkSoft,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 13),
      ],
    ),
  );
}

class ApprovalPage extends StatelessWidget {
  const ApprovalPage({required this.isLeader, required this.name, super.key});
  final bool isLeader;
  final String name;
  @override
  Widget build(BuildContext context) => AuthShell(
    child: AuthCard(
      child: Column(
        children: [
          const BrandMark(),
          const SizedBox(height: 18),
          Icon(
            isLeader
                ? Icons.hourglass_top_rounded
                : Icons.check_circle_outline_rounded,
            color: isLeader ? red : green,
            size: 44,
          ),
          const SizedBox(height: 13),
          Text(
            isLeader ? 'Approval pending' : 'You are all set!',
            style: const TextStyle(
              color: forest,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            isLeader
                ? 'Thanks, $name. Your leader account is waiting for admin approval. We will notify you once your position has been verified.'
                : 'Thanks, $name. Your MG2021 member account has been created successfully.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: inkSoft, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 22),
          if (isLeader)
            const InfoBanner(
              text: 'You can sign in after an admin approves your leader account.',
            ),
          const SizedBox(height: 21),
          PrimaryButton(
            label: 'Back to Login',
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class AuthCard extends StatelessWidget {
  const AuthCard({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .78),
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: misasiGoldLight.withValues(alpha: .9)),
      boxShadow: const [
        BoxShadow(color: deepMaroon, blurRadius: 34, offset: Offset(0, 15)),
      ],
    ),
    child: child,
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    super.key,
  });
  final String label;
  final VoidCallback onPressed;
  final bool loading;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 52,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [misasiMaroonDark, misasiMaroon],
        ),
        borderRadius: BorderRadius.circular(17),
        boxShadow: const [
          BoxShadow(color: deepMaroon, blurRadius: 13, offset: Offset(0, 7)),
        ],
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Container(
                    width: 27,
                    height: 27,
                    decoration: BoxDecoration(
                      color: misasiGold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.arrow_forward_rounded, size: 17),
                  ),
                ],
              ),
      ),
    ),
  );
}

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: selected ? misasiMaroonLight : Colors.white.withValues(alpha: .7),
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? misasiMaroon : misasiBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? misasiMaroon : misasiMaroonLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : forest,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: forest,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(color: inkSoft, fontSize: 10),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? misasiMaroon : misasiMuted,
              size: 21,
            ),
          ],
        ),
      ),
    ),
  );
}

class InfoBanner extends StatelessWidget {
  const InfoBanner({required this.text, super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: misasiGoldLight,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: misasiBorder),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline_rounded, color: misasiGoldDark, size: 17),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: misasiGoldDark,
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ),
      ],
    ),
  );
}

class StepIndicator extends StatelessWidget {
  const StepIndicator({required this.step, super.key});
  final int step;
  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      3,
      (index) => Expanded(
        child: Container(
          margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
          height: 5,
          decoration: BoxDecoration(
            color: index <= step
                ? (index == 1 ? misasiGold : misasiMaroon)
                : misasiBorder,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    ),
  );
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .82),
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: misasiGoldLight),
      boxShadow: const [
        BoxShadow(color: deepMaroon, blurRadius: 17, offset: Offset(0, 7)),
      ],
    ),
    child: const CustomPaint(painter: BrandMarkPainter()),
  );
}

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 76);
    void leaf(Path p, Color color) =>
        canvas.drawPath(p, Paint()..color = color);
    leaf(
      Path()
        ..moveTo(25, 48)
        ..cubicTo(16, 41, 16, 29, 25, 20)
        ..cubicTo(25, 31, 34, 35, 40, 39)
        ..cubicTo(36, 47, 31, 50, 25, 48)
        ..close(),
      red,
    );
    leaf(
      Path()
        ..moveTo(51, 55)
        ..cubicTo(61, 48, 60, 36, 51, 27)
        ..cubicTo(51, 37, 42, 41, 36, 45)
        ..cubicTo(40, 54, 45, 57, 51, 55)
        ..close(),
      green,
    );
    leaf(
      Path()
        ..moveTo(38, 59)
        ..cubicTo(30, 51, 31, 43, 38, 35)
        ..cubicTo(38, 44, 46, 47, 50, 51)
        ..cubicTo(47, 57, 43, 60, 38, 59)
        ..close(),
      forest,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BackdropPainter extends CustomPainter {
  const BackdropPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final paleMaroon = Paint()..color = misasiMaroonLight;
    final softGold = Paint()..color = misasiGoldLight;
    final maroonLine = Paint()
      ..color = misasiMaroon.withValues(alpha: .28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final goldLine = Paint()
      ..color = misasiGold.withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(const Offset(-22, -24), 150, paleMaroon);
    canvas.drawCircle(const Offset(-22, -24), 127, maroonLine);
    canvas.drawCircle(Offset(size.width + 30, size.height * .27), 82, softGold);
    canvas.drawCircle(Offset(size.width + 30, size.height * .27), 68, goldLine);
    canvas.drawCircle(
      Offset(size.width - 20, size.height + 38),
      129,
      paleMaroon,
    );
    canvas.drawCircle(
      Offset(size.width - 20, size.height + 38),
      111,
      maroonLine,
    );
    final dot = Paint()..color = misasiGold.withValues(alpha: .42);
    canvas.drawCircle(Offset(size.width - 56, 62), 3, dot);
    canvas.drawCircle(Offset(48, size.height - 74), 3, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
