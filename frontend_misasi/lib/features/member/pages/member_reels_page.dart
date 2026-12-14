import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_localizations.dart';
import '../services/reel_service.dart';

class MemberReelsPage extends StatefulWidget {
  const MemberReelsPage({this.accessToken, super.key});

  final String? accessToken;

  @override
  State<MemberReelsPage> createState() => _MemberReelsPageState();
}

class _MemberReelsPageState extends State<MemberReelsPage> {
  late final ReelService reelService;
  List<CommunityReel> reels = const [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    reelService = ReelService(accessToken: widget.accessToken);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final result = await reelService.fetchPublished();
      if (mounted) setState(() => reels = result);
    } catch (_) {
      if (mounted) setState(() => error = 'Unable to load reels right now.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _openReel(CommunityReel reel) async {
    if (reel.mediaUrl.isEmpty) return;
    final opened = await launchUrl(
      Uri.parse(reel.mediaUrl),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted || opened) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Unable to open this reel.')));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: deepMaroon,
        leading: IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: appWhite),
        ),
        title: Text(
          l10n.t('reels'),
          style: const TextStyle(color: appWhite, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded, color: appWhite),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: gold))
          : error != null
          ? _MessageState(message: error!, onRetry: _load)
          : reels.isEmpty
          ? _MessageState(message: l10n.t('no_reels'), onRetry: _load)
          : RefreshIndicator(
              color: gold,
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                itemCount: reels.length,
                itemBuilder: (context, index) => _ReelCard(
                  reel: reels[index],
                  mediaUrl: reels[index].mediaFileId == null
                      ? (reels[index].thumbnailUrl ?? '')
                      : reelService.fileUrl(reels[index].mediaFileId!),
                  mediaHeaders: reelService.mediaHeaders,
                  onTap: () => _openReel(reels[index]),
                ),
              ),
            ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.video_library_outlined, color: burgundy, size: 42),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: appDark, fontSize: 13),
          ),
          const SizedBox(height: 14),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    ),
  );
}

class _ReelCard extends StatelessWidget {
  const _ReelCard({
    required this.reel,
    required this.mediaUrl,
    required this.mediaHeaders,
    required this.onTap,
  });

  final CommunityReel reel;
  final String mediaUrl;
  final Map<String, String> mediaHeaders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 16),
    color: appWhite,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: softGold),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (mediaUrl.isNotEmpty)
                  Image.network(
                    mediaUrl,
                    fit: BoxFit.cover,
                    headers: mediaHeaders,
                    errorBuilder: (_, _, _) =>
                        _ReelPlaceholder(title: reel.title),
                  )
                else
                  _ReelPlaceholder(title: reel.title),
                const Center(
                  child: CircleAvatar(
                    radius: 27,
                    backgroundColor: gold,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: deepMaroon,
                      size: 34,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reel.title,
                  style: const TextStyle(
                    color: deepMaroon,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (reel.body?.isNotEmpty == true) ...[
                  const SizedBox(height: 5),
                  Text(
                    reel.body!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: appDark,
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 9),
                Text(
                  reel.authorName,
                  style: const TextStyle(
                    color: burgundy,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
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

class _ReelPlaceholder extends StatelessWidget {
  const _ReelPlaceholder({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Container(
    color: deepMaroon,
    alignment: Alignment.center,
    padding: const EdgeInsets.all(24),
    child: Text(
      title,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: softGold,
        fontSize: 22,
        fontWeight: FontWeight.w900,
      ),
    ),
  );
}
