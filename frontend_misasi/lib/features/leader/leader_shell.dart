import 'package:flutter/material.dart';

import '../auth/models/auth_models.dart';
import '../member/pages/member_events_page.dart';
import '../member/pages/member_group_page.dart';
import '../member/pages/member_home_page.dart';
import '../member/pages/member_mini_apps_page.dart';
import '../member/pages/member_account_page.dart';
import '../member/pages/announcement_composer_page.dart';
import '../member/pages/member_wallet_page.dart';
import '../../shared/app_colors.dart';
import 'pages/leadership_approvals_page.dart';
import 'pages/leadership_dashboard_page.dart';

enum LeaderArea {
  accountant,
  discipline,
  constitution,
  events,
  elections,
  chairperson,
  secretary,
  admin,
}

class LeaderShell extends StatefulWidget {
  const LeaderShell({
    required this.area,
    required this.user,
    this.onLogout,
    super.key,
  });

  final LeaderArea area;
  final AuthUser user;
  final VoidCallback? onLogout;

  @override
  State<LeaderShell> createState() => _LeaderShellState();
}

class _LeaderShellState extends State<LeaderShell> {
  int index = 0;

  String get areaName {
    switch (widget.area) {
      case LeaderArea.accountant:
        return 'Accountant';
      case LeaderArea.discipline:
        return 'Discipline';
      case LeaderArea.constitution:
        return 'Constitution';
      case LeaderArea.events:
        return 'Events';
      case LeaderArea.elections:
        return 'Elections';
      case LeaderArea.chairperson:
        return 'Chairperson';
      case LeaderArea.secretary:
        return 'Secretary';
      case LeaderArea.admin:
        return 'Administrator';
    }
  }

  void openApprovals() => setState(() => index = 4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _LeadershipDrawer(
        areaName: areaName,
        onSelected: (value) {
          Navigator.of(context).pop();
          setState(() => index = value);
        },
        onLogout: widget.onLogout,
      ),
      body: Builder(
        builder: (drawerContext) {
          final pages = [
            LeadershipDashboardPage(
              onApprovals: openApprovals,
              onMenu: () => Scaffold.of(drawerContext).openDrawer(),
            ),
            MemberGroupPage(accessToken: widget.user.accessToken),
            MemberEventsPage(onBack: () => setState(() => index = 0)),
            const LeadershipReportsPage(),
            LeadershipApprovalsPage(
              accessToken: widget.user.accessToken,
              accountant: widget.area == LeaderArea.accountant,
            ),
            MemberHomePage(
              accessToken: widget.user.accessToken,
              canPostAnnouncements: true,
              canTransfer: true,
            ),
            MemberMiniAppsPage(onBack: () => setState(() => index = 0)),
            MemberAccountPage(
              user: widget.user,
              onLogout: widget.onLogout,
              onBack: () => setState(() => index = 0),
            ),
            AnnouncementComposerPage(accessToken: widget.user.accessToken),
            MemberWalletPage(
              accessToken: widget.user.accessToken ?? '',
              canTransfer: true,
            ),
          ];
          return pages[index];
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index > 3 ? 0 : index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Members',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

class LeadershipReportsPage extends StatelessWidget {
  const LeadershipReportsPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: appBackground,
    body: Center(
      child: Text(
        'Leadership Reports',
        style: TextStyle(
          color: deepMaroon,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _LeadershipDrawer extends StatelessWidget {
  const _LeadershipDrawer({
    required this.areaName,
    required this.onSelected,
    this.onLogout,
  });

  final String areaName;
  final ValueChanged<int> onSelected;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) => Drawer(
    child: SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 23),
            decoration: const BoxDecoration(
              color: deepMaroon,
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(28)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.workspace_premium_rounded, color: gold, size: 31),
                SizedBox(height: 10),
                Text(
                  'MG2021 Leadership',
                  style: TextStyle(
                    color: appWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Manage your group securely',
                  style: TextStyle(color: softGold, fontSize: 11),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard'),
            onTap: () => onSelected(0),
          ),
          ListTile(
            leading: const Icon(Icons.groups_outlined),
            title: const Text('Members'),
            onTap: () => onSelected(1),
          ),
          ListTile(
            leading: const Icon(Icons.apps_rounded),
            title: const Text('Mini Apps'),
            onTap: () => onSelected(6),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Member Home'),
            onTap: () => onSelected(5),
          ),
          ListTile(
            leading: const Icon(Icons.fact_check_outlined),
            title: const Text('Approvals'),
            onTap: () => onSelected(4),
          ),
          ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: const Text('Post Announcement'),
            onTap: () => onSelected(8),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Contributions'),
            onTap: () => onSelected(9),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text('$areaName Account'),
            onTap: () => onSelected(7),
          ),
          const Spacer(),
          if (onLogout != null)
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: burgundy),
              title: const Text(
                'Toka',
                style: TextStyle(color: burgundy, fontWeight: FontWeight.w700),
              ),
              onTap: onLogout,
            ),
        ],
      ),
    ),
  );
}
