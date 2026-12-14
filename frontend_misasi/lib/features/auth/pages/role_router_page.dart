import 'package:flutter/material.dart';

import '../../leader/leader_shell.dart';
import '../../member/member_shell.dart';
import '../models/auth_models.dart';

/// Converts the authenticated user's role into the correct application shell.
/// The role should come from the authenticated backend response, never from a
/// navigation tab selected by the user.
class RoleRouterPage extends StatelessWidget {
  const RoleRouterPage({required this.user, this.onLogout, super.key});

  final AuthUser user;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    switch (user.role) {
      case UserRole.member:
        return MemberShell(user: user, onLogout: onLogout);
      case UserRole.admin:
      case UserRole.chairperson:
      case UserRole.secretary:
        return LeaderShell(
          area: _leaderArea(user.role),
          user: user,
          onLogout: onLogout,
        );
      case UserRole.accountant:
        return LeaderShell(
          area: LeaderArea.accountant,
          user: user,
          onLogout: onLogout,
        );
      case UserRole.discipline:
        return LeaderShell(
          area: LeaderArea.discipline,
          user: user,
          onLogout: onLogout,
        );
      case UserRole.constitution:
        return LeaderShell(
          area: LeaderArea.constitution,
          user: user,
          onLogout: onLogout,
        );
      case UserRole.viceChair:
      case UserRole.deputySecretary:
        return LeaderShell(
          area: LeaderArea.events,
          user: user,
          onLogout: onLogout,
        );
    }
  }

  static LeaderArea _leaderArea(UserRole role) {
    switch (role) {
      case UserRole.chairperson:
        return LeaderArea.chairperson;
      case UserRole.secretary:
        return LeaderArea.secretary;
      default:
        return LeaderArea.admin;
    }
  }
}
