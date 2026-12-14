import 'package:flutter/material.dart';

import '../auth/models/auth_models.dart';
import '../auth/pages/onboarding_page.dart';
import '../../shared/app_colors.dart';
import '../../shared/app_localizations.dart';
import '../../shared/mg2021_logo.dart';
import 'pages/member_account_page.dart';
import 'pages/member_events_page.dart';
import 'pages/member_home_page.dart';
import 'pages/member_mini_apps_page.dart';
import 'pages/member_group_page.dart';

class MemberShell extends StatefulWidget {
  const MemberShell({
    this.user,
    this.onLogout,
    this.isAuthenticated = false,
    super.key,
  });

  final AuthUser? user;
  final VoidCallback? onLogout;
  final bool isAuthenticated;

  @override
  State<MemberShell> createState() => _MemberShellState();
}

class _MemberShellState extends State<MemberShell> {
  int index = 0;

  late List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = _buildPages();
  }

  @override
  void didUpdateWidget(covariant MemberShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isAuthenticated != widget.isAuthenticated ||
        oldWidget.user?.id != widget.user?.id) {
      pages = _buildPages();
    }
  }

  bool get authenticated => widget.user != null || widget.isAuthenticated;

  void requireLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingPage(openLogin: true)),
    );
  }

  List<Widget> _buildPages() {
    if (!authenticated) {
      // The public landing experience is available without an account. Only
      // member-specific areas should ask the visitor to sign in.
      return [
        MemberHomePage(onRequireLogin: requireLogin),
        MemberMiniAppsPage(onBack: () => setState(() => index = 0)),
        ...List<Widget>.generate(
          3,
          (_) => AuthRequiredPage(onRequireLogin: requireLogin),
        ),
      ];
    }

    final user =
        widget.user ??
        const AuthUser(id: '', name: 'MG2021 Member', role: UserRole.member);
    return [
      MemberHomePage(
        accessToken: user.accessToken,
        canPostAnnouncements: user.role != UserRole.member,
        isAuthenticated: true,
      ),
      MemberMiniAppsPage(onBack: () => setState(() => index = 0)),
      MemberGroupPage(accessToken: user.accessToken),
      MemberEventsPage(onBack: () => setState(() => index = 0)),
      MemberAccountPage(
        user: user,
        onLogout: widget.onLogout,
        onBack: () => setState(() => index = 0),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: _BankingBottomNavigation(
        selectedIndex: index,
        onSelected: (value) {
          if (!authenticated && value > 1) {
            requireLogin();
            return;
          }
          setState(() => index = value);
        },
      ),
    );
  }
}

class AuthRequiredPage extends StatelessWidget {
  const AuthRequiredPage({required this.onRequireLogin, super.key});

  final VoidCallback onRequireLogin;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    body: Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: .12,
            child: Image.asset(mg2021BackgroundAsset, fit: BoxFit.cover),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  color: deepMaroon,
                  size: 46,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Tafadhali ingia kwanza',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: deepMaroon,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Ingia au jisajili ili kuona taarifa na kutumia huduma za MG2021.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: appDark, fontSize: 12),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: onRequireLogin,
                  child: const Text('Ingia / Jisajili'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _BankingBottomNavigation extends StatelessWidget {
  const _BankingBottomNavigation({
    required this.selectedIndex,
    required this.onSelected,
  });
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const destinations = [
    (Icons.home_outlined, 'home'),
    (Icons.apps_rounded, 'mini_apps'),
    (Icons.groups_outlined, 'members'),
    (Icons.event_outlined, 'events_tab'),
    (Icons.person_outline, 'account'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 78,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: deepMaroon,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
                ),
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: List.generate(
                    destinations.length,
                    (index) => Expanded(
                      child: InkWell(
                        onTap: () => onSelected(index),
                        child: Column(
                          children: [
                            if (index == 2)
                              const SizedBox(height: 25)
                            else
                              Icon(
                                destinations[index].$1,
                                color: selectedIndex == index ? gold : appWhite,
                                size: 20,
                              ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.t(destinations[index].$2),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selectedIndex == index ? gold : appWhite,
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -19,
                left: constraints.maxWidth / 2 - 24,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onSelected(2),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: gold,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: deepMaroon,
                            blurRadius: 7,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.qr_code_scanner_rounded,
                        color: deepMaroon,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
