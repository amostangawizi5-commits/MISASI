import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../auth/models/auth_models.dart';

class MemberAccountPage extends StatelessWidget {
  const MemberAccountPage({
    required this.user,
    this.onLogout,
    this.onBack,
    super.key,
  });

  final AuthUser user;
  final VoidCallback? onLogout;
  final VoidCallback? onBack;

  String get roleName {
    switch (user.role) {
      case UserRole.member:
        return 'Member';
      case UserRole.chairperson:
        return 'Chairperson';
      case UserRole.secretary:
        return 'Secretary';
      case UserRole.accountant:
        return 'Accountant';
      case UserRole.discipline:
        return 'Discipline';
      case UserRole.constitution:
        return 'Constitution';
      case UserRole.viceChair:
        return 'Vice Chair';
      case UserRole.deputySecretary:
        return 'Deputy Secretary';
      case UserRole.admin:
        return 'Administrator';
    }
  }

  @override
  Widget build(BuildContext context) {
    final initial = user.name.trim().isEmpty ? '?' : user.name.trim()[0];
    return Scaffold(
      backgroundColor: appWhite,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 190,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [deepMaroon, burgundy, misasiMaroonLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(30),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: IconButton(
                      onPressed: onBack,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: appWhite,
                        size: 18,
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 25,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          color: appWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 17,
                    right: 13,
                    child: IconButton(
                      onPressed: () => _message(
                        context,
                        'Mipangilio ya akaunti inakuja hivi karibuni.',
                      ),
                      icon: const Icon(
                        Icons.settings_rounded,
                        color: appWhite,
                        size: 21,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -44,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: appWhite,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          backgroundColor: softGold,
                          child: Text(
                            initial.toUpperCase(),
                            style: const TextStyle(
                              color: deepMaroon,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 55),
            Center(
              child: Text(
                user.name,
                style: const TextStyle(
                  color: appDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Center(
              child: Text(
                user.phone?.isNotEmpty == true ? user.phone! : roleName,
                style: const TextStyle(color: appDark, fontSize: 11),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: deepMaroon, size: 15),
                    const SizedBox(width: 5),
                    Text(
                      'Active $roleName',
                      style: const TextStyle(
                        color: deepMaroon,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _AccountItem(
                    icon: Icons.badge_outlined,
                    title: 'Kadi yangu ya uanachama',
                    onTap: () => _message(context, 'Kadi yako ya uanachama.'),
                  ),
                  _AccountItem(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Michango yangu',
                    onTap: () => _message(context, 'Michango yako.'),
                  ),
                  _AccountItem(
                    icon: Icons.calendar_month_outlined,
                    title: 'Matukio yangu',
                    onTap: () => _message(context, 'Matukio yako.'),
                  ),
                  _AccountItem(
                    icon: Icons.settings_outlined,
                    title: 'Mipangilio',
                    onTap: () => _message(
                      context,
                      'Mipangilio ya akaunti inakuja hivi karibuni.',
                    ),
                  ),
                  _AccountItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Msaada na Support',
                    onTap: () => _message(context, 'Msaada wa MG2021.'),
                  ),
                ],
              ),
            ),
            if (onLogout != null) ...[
              const SizedBox(height: 18),
              TextButton(
                onPressed: onLogout,
                child: const Text(
                  'Toka',
                  style: TextStyle(
                    color: gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  static void _message(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _AccountItem extends StatelessWidget {
  const _AccountItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 49,
      child: Row(
        children: [
          Icon(icon, color: burgundy, size: 20),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: appDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: appDark, size: 20),
        ],
      ),
    ),
  );
}
