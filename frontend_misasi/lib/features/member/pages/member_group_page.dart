import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_localizations.dart';
import '../services/member_directory_service.dart';
import '../widgets/member_widgets.dart';
import 'member_profile_page.dart';

class MemberGroupPage extends StatefulWidget {
  const MemberGroupPage({this.accessToken, super.key});

  final String? accessToken;

  @override
  State<MemberGroupPage> createState() => _MemberGroupPageState();
}

class _MemberGroupPageState extends State<MemberGroupPage> {
  late final MemberDirectoryService directoryService;
  List<DirectoryMember> members = const [];
  bool loading = true;
  int selectedTab = 0;

  @override
  void initState() {
    super.initState();
    directoryService = MemberDirectoryService(accessToken: widget.accessToken);
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    try {
      final result = await directoryService.fetchMembers();
      if (mounted) setState(() => members = result);
    } catch (_) {
      // The directory can be empty while the backend is being configured.
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leaders = members.where((member) => member.isLeader).toList();
    final ordinary = members.where((member) => !member.isLeader).toList();
    final visible = selectedTab == 0 ? leaders : ordinary;

    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: deepMaroon,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: appWhite),
        ),
        title: Text(
          l10n.t('members'),
          style: const TextStyle(color: appWhite, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: appWhite,
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: softGold),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 27,
                  backgroundColor: softGold,
                  child: Icon(
                    Icons.groups_rounded,
                    color: memberGreen,
                    size: 29,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MG2021 Community',
                        style: TextStyle(
                          color: memberForest,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${members.length} ${l10n.t('members').toLowerCase()}',
                        style: const TextStyle(
                          color: memberMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: softGold.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _MemberTab(
                  label: l10n.t('leaders'),
                  selected: selectedTab == 0,
                  onTap: () => setState(() => selectedTab = 0),
                ),
                _MemberTab(
                  label: l10n.t('ordinary_members'),
                  selected: selectedTab == 1,
                  onTap: () => setState(() => selectedTab = 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          MemberSectionTitle(
            selectedTab == 0
                ? l10n.t('group_leaders')
                : l10n.t('ordinary_members'),
          ),
          const SizedBox(height: 8),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator(color: gold)),
            )
          else if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  l10n.t('no_members'),
                  style: const TextStyle(color: memberMuted, fontSize: 12),
                ),
              ),
            )
          else
            for (final member in visible)
              _MemberDirectoryCard(
                member: member,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MemberProfilePage(member: member),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _MemberTab extends StatelessWidget {
  const _MemberTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? deepMaroon : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? appWhite : deepMaroon,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );
}

class _MemberDirectoryCard extends StatelessWidget {
  const _MemberDirectoryCard({required this.member, required this.onTap});

  final DirectoryMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial = member.name.trim().isEmpty ? '?' : member.name.trim()[0];
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: appWhite,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: softGold,
          backgroundImage: member.photoUrl == null
              ? null
              : NetworkImage(member.photoUrl!),
          child: member.photoUrl == null
              ? Text(
                  initial.toUpperCase(),
                  style: const TextStyle(
                    color: memberRed,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : null,
        ),
        title: Text(
          member.name,
          style: const TextStyle(
            color: memberForest,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          [
            if (member.username?.isNotEmpty == true) '@${member.username}',
            member.roles.isEmpty ? 'MG2021 Member' : member.roles.join(' • '),
          ].join(' • '),
          style: const TextStyle(color: memberMuted, fontSize: 10),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: memberMuted),
      ),
    );
  }
}
