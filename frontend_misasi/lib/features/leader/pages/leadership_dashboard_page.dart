import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

class LeadershipDashboardPage extends StatelessWidget {
  const LeadershipDashboardPage({
    required this.onApprovals,
    required this.onMenu,
    super.key,
  });

  final VoidCallback onApprovals;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    body: SafeArea(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
            decoration: const BoxDecoration(
              color: deepMaroon,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: onMenu,
                  icon: const Icon(Icons.menu_rounded, color: appWhite),
                ),
                const Icon(
                  Icons.workspace_premium_rounded,
                  color: gold,
                  size: 27,
                ),
                const SizedBox(width: 10),
                const Text(
                  'Leadership Dashboard',
                  style: TextStyle(
                    color: appWhite,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onApprovals,
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: appWhite,
                  ),
                  tooltip: 'Approvals',
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _TotalMembersCard(onApprovals: onApprovals),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.person_add_alt_1_rounded,
                        title: 'Pending Approvals',
                        value: '12',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.event_available_rounded,
                        title: 'Upcoming Events',
                        value: '3',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.account_balance_wallet_outlined,
                        title: 'Total Funds',
                        value: 'TZS 8.7M',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.bar_chart_rounded,
                        title: 'Votes This Year',
                        value: '245',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _ApprovalSection(onApprovals: onApprovals),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: onApprovals,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Manage Group'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: deepMaroon,
                      foregroundColor: appWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TotalMembersCard extends StatelessWidget {
  const _TotalMembersCard({required this.onApprovals});

  final VoidCallback onApprovals;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 5,
    shadowColor: deepMaroon.withValues(alpha: .25),
    color: gold,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 18, 14),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Members',
                  style: TextStyle(
                    color: deepMaroon,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '542',
                  style: TextStyle(
                    color: deepMaroon,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onApprovals,
            icon: const Icon(Icons.groups_rounded, color: deepMaroon, size: 39),
          ),
        ],
      ),
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 2,
    color: appWhite,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: SizedBox(
      height: 112,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: burgundy, size: 25),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: appDark,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: deepMaroon,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ApprovalSection extends StatelessWidget {
  const _ApprovalSection({required this.onApprovals});

  final VoidCallback onApprovals;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    elevation: 0,
    color: appWhite,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: softGold),
    ),
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(15, 13, 15, 7),
          child: Row(
            children: [
              Icon(Icons.fact_check_outlined, color: burgundy, size: 20),
              SizedBox(width: 8),
              Text(
                'Vitu vya kuidhinisha',
                style: TextStyle(
                  color: deepMaroon,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const _ApprovalRow(
          icon: Icons.person_add_alt_1_rounded,
          title: 'Member registrations',
          count: '8',
        ),
        const _ApprovalRow(
          icon: Icons.event_note_outlined,
          title: 'Event reports',
          count: '3',
        ),
        const _ApprovalRow(
          icon: Icons.payments_outlined,
          title: 'Payment requests',
          count: '1',
        ),
        TextButton(
          onPressed: onApprovals,
          child: const Text('View all approvals'),
        ),
      ],
    ),
  );
}

class _ApprovalRow extends StatelessWidget {
  const _ApprovalRow({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final String count;

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    leading: Icon(icon, color: burgundy, size: 19),
    title: Text(
      title,
      style: const TextStyle(
        color: appDark,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
    trailing: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: softGold,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        count,
        style: const TextStyle(
          color: deepMaroon,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}
