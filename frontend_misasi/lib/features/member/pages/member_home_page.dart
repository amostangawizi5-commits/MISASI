import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_localizations.dart';
import '../../../shared/feature_placeholder_page.dart';
import '../../../shared/language_picker.dart';
import '../../../shared/mg2021_logo.dart';
import 'member_reels_page.dart';
import 'announcement_composer_page.dart';
import 'member_announcements_page.dart';
import 'share_post_page.dart';
import 'member_contributions_page.dart';
import 'member_wallet_page.dart';
import 'member_group_page.dart';
import '../widgets/member_registration_sheet.dart';

class MemberHomePage extends StatelessWidget {
  const MemberHomePage({
    this.accessToken,
    this.canPostAnnouncements = false,
    this.canTransfer = false,
    this.isAuthenticated = false,
    this.onRequireLogin,
    super.key,
  });

  final String? accessToken;
  final bool canPostAnnouncements;
  final bool canTransfer;
  final bool isAuthenticated;
  final VoidCallback? onRequireLogin;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    drawer: _HomeDrawer(
      accessToken: accessToken,
      canTransfer: canTransfer,
      isAuthenticated: isAuthenticated,
    ),
    body: Stack(
      children: [
        Positioned.fill(
          child: Opacity(
            opacity: .08,
            child: Image.asset(
              mg2021BackgroundAsset,
              fit: BoxFit.cover,
              cacheWidth: (MediaQuery.sizeOf(context).width * 2).round(),
              cacheHeight: (MediaQuery.sizeOf(context).height * 2).round(),
            ),
          ),
        ),
        Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              child: Builder(
                builder: (context) => _HomeTopBar(
                  onMenu: () => Scaffold.of(context).openDrawer(),
                  onSearch: () =>
                      _message(context, 'Utafutaji utapatikana hivi karibuni.'),
                  onNotifications: () =>
                      _message(context, 'Huna taarifa mpya kwa sasa.'),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
                children: [
                  const Center(child: Mg2021Logo(width: 118, height: 54)),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      AppLocalizations.of(context).t('register_account'),
                      style: TextStyle(
                        color: burgundy,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: SizedBox(
                      width: 150,
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () => showRegistrationSheet(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: deepMaroon,
                          foregroundColor: appWhite,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context).t('register'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  _QuickAccessGrid(
                    accessToken: accessToken,
                    canPostAnnouncements: canPostAnnouncements,
                    isAuthenticated: isAuthenticated,
                    onRequireLogin: onRequireLogin,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context).t('new_updates'),
                    style: TextStyle(
                      color: deepMaroon,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _PromoCard(
                        label: 'community',
                        icon: Icons.groups_rounded,
                        onTap: () => _message(
                          context,
                          'Karibu kwenye jumuiya ya MG2021.',
                        ),
                      ),
                      const SizedBox(width: 12),
                      _PromoCard(
                        label: 'events',
                        icon: Icons.event_available_rounded,
                        onTap: () => _message(
                          context,
                          'Matukio ya MG2021 yanakuja hivi karibuni.',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  static void _message(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  static void _showMoreServices(
    BuildContext context, {
    required bool isAuthenticated,
    String? accessToken,
  }) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: appWhite,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Text(
                l10n.t('more_services'),
                style: const TextStyle(
                  color: deepMaroon,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              _MoreServiceTile(
                icon: Icons.how_to_vote_rounded,
                title: l10n.t('election_system'),
                subtitle: l10n.t('election_system_subtitle'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FeaturePlaceholderPage(
                        title: l10n.t('election_system'),
                        subtitle: l10n.t('election_system_subtitle'),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 9),
              _MoreServiceTile(
                icon: Icons.account_balance_wallet_outlined,
                title: l10n.t('my_contributions'),
                subtitle: isAuthenticated
                    ? l10n.t('view_contributions_subtitle')
                    : l10n.t('login_to_view_contributions'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => isAuthenticated
                          ? MemberContributionsPage(accessToken: accessToken)
                          : FeaturePlaceholderPage(
                              title: l10n.t('my_contributions'),
                              subtitle: l10n.t('login_to_view_contributions'),
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 9),
              _MoreServiceTile(
                icon: Icons.groups_rounded,
                title: l10n.t('all_leaders'),
                subtitle: l10n.t('all_leaders_subtitle'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MemberGroupPage(accessToken: accessToken),
                    ),
                  );
                },
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreServiceTile extends StatelessWidget {
  const _MoreServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    tileColor: appBackground,
    leading: Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: softGold,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, color: burgundy),
    ),
    title: Text(
      title,
      style: const TextStyle(
        color: deepMaroon,
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    ),
    subtitle: Text(subtitle, style: const TextStyle(color: appDark, fontSize: 10)),
    trailing: const Icon(Icons.chevron_right_rounded, color: burgundy),
  );
}

class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer({
    this.accessToken,
    this.canTransfer = false,
    this.isAuthenticated = false,
  });

  final String? accessToken;
  final bool canTransfer;
  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: appWhite,
    child: SafeArea(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
            decoration: const BoxDecoration(
              color: deepMaroon,
              borderRadius: BorderRadius.only(bottomRight: Radius.circular(28)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Mg2021Logo(width: 112, height: 50),
                SizedBox(height: 12),
                Text(
                  'MG2021 Member',
                  style: TextStyle(
                    color: appWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Karibu kwenye jumuiya yetu',
                  style: TextStyle(color: softGold, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _DrawerItem(
            icon: Icons.home_outlined,
            title: 'home',
            onTap: () => Navigator.pop(context),
          ),
          _DrawerItem(
            icon: Icons.apps_rounded,
            title: 'mini_apps',
            onTap: () => Navigator.pop(context),
          ),
          if (isAuthenticated) ...[
            _DrawerItem(
              icon: Icons.account_balance_wallet_outlined,
              title: 'contributions',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        MemberContributionsPage(accessToken: accessToken),
                  ),
                );
              },
            ),
            _DrawerItem(
              icon: Icons.account_balance_rounded,
              title: 'wallet',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => MemberWalletPage(
                      accessToken: accessToken ?? '',
                      canTransfer: canTransfer,
                    ),
                  ),
                );
              },
            ),
            _DrawerItem(
              icon: Icons.person_outline,
              title: 'account',
              onTap: () => Navigator.pop(context),
            ),
          ],
          _DrawerItem(
            icon: Icons.help_outline,
            title: 'help',
            onTap: () => _showMessage(
              context,
              'Msaada wa MG2021 unakuja hivi karibuni.',
            ),
          ),
          _DrawerItem(
            icon: Icons.settings_outlined,
            title: 'settings',
            onTap: () =>
                _showMessage(context, 'Mipangilio inakuja hivi karibuni.'),
          ),
          _DrawerItem(
            icon: Icons.language_rounded,
            title: 'change_language',
            onTap: () {
              Navigator.pop(context);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) showLanguagePicker(context);
              });
            },
          ),
        ],
      ),
    ),
  );

  static void _showMessage(BuildContext context, String message) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: burgundy),
    title: Text(
      AppLocalizations.of(context).t(title),
      style: const TextStyle(
        color: deepMaroon,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    ),
    onTap: onTap,
  );
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({
    required this.onMenu,
    required this.onSearch,
    required this.onNotifications,
  });
  final VoidCallback onMenu;
  final VoidCallback onSearch;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: const BoxDecoration(
      color: deepMaroon,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
    ),
    child: Row(
      children: [
        IconButton(
          onPressed: onMenu,
          icon: const Icon(Icons.menu_rounded, color: appWhite),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 30),
        ),
        const SizedBox(width: 6),
        Text(
          AppLocalizations.of(context).t('welcome_back'),
          style: const TextStyle(
            color: appWhite,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onSearch,
          icon: const Icon(Icons.search_rounded, color: appWhite, size: 20),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32),
        ),
        IconButton(
          onPressed: onNotifications,
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: appWhite,
            size: 20,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32),
        ),
      ],
    ),
  );
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({
    this.accessToken,
    this.canPostAnnouncements = false,
    this.isAuthenticated = false,
    this.onRequireLogin,
  });

  final String? accessToken;
  final bool canPostAnnouncements;
  final bool isAuthenticated;
  final VoidCallback? onRequireLogin;

  static const writeActions = {
    'leader_announcement',
    'share_post',
    'send_money',
    'receive_money',
    'loans',
  };

  static const items = [
    (Icons.campaign_outlined, 'leader_announcement', burgundy),
    (Icons.notifications_active_outlined, 'announcements', gold),
    (Icons.share_outlined, 'share_post', logoBlue),
    (Icons.video_library_outlined, 'view_reels', burgundy),
    (Icons.send_to_mobile_rounded, 'send_money', logoBlue),
    (Icons.call_received_rounded, 'receive_money', gold),
    (Icons.credit_score_outlined, 'loans', burgundy),
    (Icons.more_vert_rounded, 'see_all', logoBlue),
  ];

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: items.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      mainAxisExtent: 64,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
    ),
    itemBuilder: (context, index) => InkWell(
      onTap: () {
        if (!isAuthenticated && writeActions.contains(items[index].$2)) {
          onRequireLogin?.call();
          return;
        }
        if (items[index].$2 == 'see_all') {
          MemberHomePage._showMoreServices(
            context,
            isAuthenticated: isAuthenticated,
            accessToken: accessToken,
          );
          return;
        }
        if (items[index].$2 == 'announcements') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MemberAnnouncementsPage(accessToken: accessToken),
            ),
          );
          return;
        }
        if (items[index].$2 == 'leader_announcement' && canPostAnnouncements) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  AnnouncementComposerPage(accessToken: accessToken),
            ),
          );
          return;
        }
        if (items[index].$2 == 'share_post') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => SharePostPage(accessToken: accessToken),
            ),
          );
          return;
        }
        if (items[index].$2 == 'view_reels') {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MemberReelsPage(accessToken: accessToken),
            ),
          );
          return;
        }
        MemberHomePage._message(
          context,
          '${AppLocalizations.of(context).t(items[index].$2)} itapatikana hivi karibuni.',
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Icon(items[index].$1, color: items[index].$3, size: 23),
          const SizedBox(height: 5),
          Text(
            AppLocalizations.of(context).t(items[index].$2),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: deepMaroon,
              fontSize: 8,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    ),
  );
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: deepMaroon,
          border: Border.all(color: burgundy, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, color: gold, size: 23),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppLocalizations.of(context).t(label),
                style: const TextStyle(
                  color: gold,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
