import 'package:flutter/material.dart';

import 'pages/admin_account_page.dart';
import 'pages/admin_approvals_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/admin_members_page.dart';
import 'widgets/admin_drawer.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int index = 0;

  final pages = const [
    AdminDashboardPage(),
    AdminApprovalsPage(),
    AdminMembersPage(),
    AdminAccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AdminDrawer(),
      body: pages[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            label: 'Approvals',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Members',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
