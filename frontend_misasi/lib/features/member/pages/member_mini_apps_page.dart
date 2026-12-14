import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_localizations.dart';
import '../../../shared/feature_placeholder_page.dart';
import '../../../shared/mg2021_logo.dart';

class MemberMiniAppsPage extends StatefulWidget {
  const MemberMiniAppsPage({this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  State<MemberMiniAppsPage> createState() => _MemberMiniAppsPageState();

  static const featured = [
    _MiniApp(
      icon: Icons.facebook,
      title: 'Facebook',
      url: 'https://www.facebook.com',
      mobileUrl: 'fb://facewebmodal/f?href=https://www.facebook.com',
      mobileUrls: [
        'intent://facewebmodal/f?href=https://www.facebook.com#Intent;scheme=fb;package=com.facebook.katana;end',
      ],
      assetPath: 'assets/images/facebook.png',
    ),
    _MiniApp(
      icon: Icons.camera_alt_outlined,
      title: 'Instagram',
      url: 'https://www.instagram.com',
      mobileUrl: 'instagram://app',
      mobileUrls: [
        'intent://app#Intent;scheme=instagram;package=com.instagram.android;end',
      ],
      assetPath: 'assets/images/instgrm.png',
    ),
    _MiniApp(
      icon: Icons.sports_soccer_rounded,
      title: 'BetPawa',
      url: 'https://www.betpawa.co.tz',
      mobileUrl: 'betpawa://',
      assetPath: 'assets/images/betpawa.png',
    ),
    _MiniApp(
      icon: Icons.music_note_rounded,
      title: 'TikTok',
      url: 'https://www.tiktok.com',
      mobileUrl: 'snssdk1233://',
      mobileUrls: [
        'intent://feed#Intent;scheme=snssdk1233;package=com.zhiliaoapp.musically;end',
      ],
      assetPath: 'assets/images/tiktok.png',
    ),
  ];

  static const services = [
    _MiniApp(
      icon: Icons.how_to_vote_rounded,
      title: 'Election System',
      url: '',
      assetPath: 'assets/images/ES.png',
      internalPage: FeaturePlaceholderPage(
        title: 'MG2021 Election System',
        subtitle:
            'Manage leadership elections, candidates and voting securely.',
      ),
    ),
  ];

  static const moreApps = [
    _MiniApp(
      icon: Icons.chat_rounded,
      title: 'WhatsApp',
      url: 'https://web.whatsapp.com',
      mobileUrl: 'whatsapp://send?text=MG2021',
      mobileUrls: [
        'intent://send?text=MG2021#Intent;scheme=whatsapp;package=com.whatsapp;end',
      ],
      assetPath: 'assets/images/whatsap.png',
    ),
    _MiniApp(
      icon: Icons.play_circle_outline_rounded,
      title: 'YouTube',
      url: 'https://www.youtube.com',
      mobileUrl: 'youtube://www.youtube.com',
      mobileUrls: [
        'intent://www.youtube.com#Intent;scheme=https;package=com.google.android.youtube;end',
      ],
      assetPath: 'assets/images/youtube.png',
    ),
    _MiniApp(
      icon: Icons.alternate_email_rounded,
      title: 'X',
      url: 'https://x.com',
      mobileUrl: 'twitter://timeline',
      mobileUrls: [
        'intent://timeline#Intent;scheme=twitter;package=com.twitter.android;end',
      ],
      assetPath: 'assets/images/X.png',
    ),
    _MiniApp(
      icon: Icons.search_rounded,
      title: 'Google',
      url: 'https://www.google.com',
      mobileUrl: 'google://',
      mobileUrls: [
        'intent://search#Intent;scheme=google;package=com.google.android.googlequicksearchbox;end',
      ],
      assetPath: 'assets/images/google.png',
    ),
    _MiniApp(
      icon: Icons.account_balance_wallet_outlined,
      title: 'NMB Mkononi',
      url: 'https://www.nmbbank.co.tz',
      mobileUrl: 'nmbmobile://',
      assetPath: 'assets/images/nmbmkonoi.png',
    ),
    _MiniApp(
      icon: Icons.phone_android_rounded,
      title: 'SimBanking',
      url: 'https://www.crdbbank.co.tz',
      mobileUrl: 'crdbsim://',
      assetPath: 'assets/images/simbanking.png',
    ),
  ];

  static List<_MiniApp> get allApps => [
    ...featured,
    ...moreApps,
    ...services,
  ];

  static List<_MiniApp> get socialApps => [
    ...featured.where(
      (app) => const {'Facebook', 'Instagram', 'TikTok'}.contains(app.title),
    ),
    ...socialExtras,
  ];

  static List<_MiniApp> get socialExtras =>
      moreApps.where((app) => const {'WhatsApp', 'YouTube', 'X'}.contains(app.title)).toList();

  static List<_MiniApp> get serviceApps => [
    ...moreApps.where(
      (app) => const {'Google', 'NMB Mkononi', 'SimBanking'}.contains(app.title),
    ),
    ...services,
  ];
}

class _MemberMiniAppsPageState extends State<MemberMiniAppsPage> {
  String selectedCategory = 'all';

  List<_MiniApp> get selectedApps {
    switch (selectedCategory) {
      case 'social_apps':
        return MemberMiniAppsPage.socialApps;
      case 'featured_apps':
        return MemberMiniAppsPage.featured;
      case 'services':
        return MemberMiniAppsPage.serviceApps;
      default:
        return MemberMiniAppsPage.allApps;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(
      backgroundColor: deepMaroon,
      leading: IconButton(
        onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: appWhite,
          size: 18,
        ),
      ),
      title: Text(
        AppLocalizations.of(context).t('mini_apps'),
        style: TextStyle(color: appWhite, fontWeight: FontWeight.w800),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.search_rounded, color: appWhite),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        const _MiniAppsBanner(),
        const SizedBox(height: 12),
        _CategoryChips(
          selected: selectedCategory,
          onSelected: (category) => setState(() => selectedCategory = category),
        ),
        const SizedBox(height: 18),
        if (selectedCategory == 'all') ...[
          _Section(title: 'featured_apps', apps: MemberMiniAppsPage.featured),
          const SizedBox(height: 18),
          _Section(title: 'social_apps', apps: MemberMiniAppsPage.socialExtras),
          const SizedBox(height: 18),
          _Section(title: 'services', apps: MemberMiniAppsPage.serviceApps),
        ] else
          _Section(title: selectedCategory, apps: selectedApps),
      ],
    ),
  );
}

class _MiniAppsBanner extends StatelessWidget {
  const _MiniAppsBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 126,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: deepMaroon,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -32,
            top: -33,
            child: Container(
              width: 170,
              height: 170,
              decoration: const BoxDecoration(
                color: gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 15,
            child: Mg2021Logo(width: 78, height: 32),
          ),
          Positioned(
            left: 17,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.t('mini_app_store'),
                  style: TextStyle(
                    color: appWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.t('do_more'),
                  style: TextStyle(
                    color: softGold,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            right: 21,
            bottom: 16,
            child: Icon(Icons.apps_rounded, color: deepMaroon, size: 55),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelected});

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 37,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        _CategoryChip(
          label: 'all',
          selected: selected == 'all',
          onTap: () => onSelected('all'),
        ),
        _CategoryChip(
          label: 'social_apps',
          selected: selected == 'social_apps',
          onTap: () => onSelected('social_apps'),
        ),
        _CategoryChip(
          label: 'featured_apps',
          selected: selected == 'featured_apps',
          onTap: () => onSelected('featured_apps'),
        ),
        _CategoryChip(
          label: 'services',
          selected: selected == 'services',
          onTap: () => onSelected('services'),
        ),
      ],
    ),
  );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ActionChip(
      onPressed: onTap,
      backgroundColor: selected ? deepMaroon : appWhite,
      side: BorderSide(color: selected ? deepMaroon : softGold),
      label: Text(
        AppLocalizations.of(context).t(label),
        style: TextStyle(
          color: selected ? appWhite : appDark,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.apps});
  final String title;
  final List<_MiniApp> apps;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Text(
            AppLocalizations.of(context).t(title),
            style: const TextStyle(
              color: deepMaroon,
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              foregroundColor: deepMaroon,
              backgroundColor: gold,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              AppLocalizations.of(context).t('view_all'),
              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
      const SizedBox(height: 9),
      GridView.builder(
        itemCount: apps.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 1.25,
        ),
        itemBuilder: (context, index) => _MiniAppTile(
          app: apps[index],
          accentColor: index.isEven ? deepMaroon : gold,
        ),
      ),
    ],
  );
}

class _MiniApp {
  const _MiniApp({
    required this.icon,
    required this.title,
    required this.url,
    this.assetPath,
    this.mobileUrl,
    this.mobileUrls = const [],
    this.internalPage,
  });
  final IconData icon;
  final String title;
  final String url;
  final String? mobileUrl;
  final List<String> mobileUrls;
  final String? assetPath;
  final Widget? internalPage;
}

class _MiniAppTile extends StatelessWidget {
  const _MiniAppTile({required this.app, required this.accentColor});
  final _MiniApp app;
  final Color accentColor;

  Future<void> _open(BuildContext context) async {
    if (app.internalPage != null) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => app.internalPage!));
      return;
    }
    final targets = [
      ...app.mobileUrls.map(Uri.parse),
      if (app.mobileUrl != null) Uri.parse(app.mobileUrl!),
      Uri.parse(app.url),
    ];
    for (final target in targets) {
      try {
        if (await launchUrl(target, mode: LaunchMode.externalApplication)) {
          return;
        }
      } catch (_) {}
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Unable to open ${app.title}.')));
  }

  @override
  Widget build(BuildContext context) => Card(
    color: accentColor,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(
        color: accentColor == deepMaroon ? burgundy : softGold,
        width: 1.2,
      ),
    ),
    child: InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: accentColor == deepMaroon ? softGold : deepMaroon,
              // Keep the icon tile corners at roughly 25% of its size.
              borderRadius: BorderRadius.circular(20),
            ),
            child: app.assetPath == null
                ? Icon(
                    app.icon,
                    color: accentColor == deepMaroon ? deepMaroon : gold,
                    size: 21,
                  )
                : Image.asset(app.assetPath!, fit: BoxFit.contain),
          ),
          const SizedBox(height: 4),
          Text(
            app.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: accentColor == gold ? deepMaroon : appWhite,
              fontSize: 8,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    ),
  );
}
