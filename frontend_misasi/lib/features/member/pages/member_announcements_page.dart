import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../services/announcement_service.dart';

class MemberAnnouncementsPage extends StatefulWidget {
  const MemberAnnouncementsPage({required this.accessToken, super.key});

  final String? accessToken;

  @override
  State<MemberAnnouncementsPage> createState() =>
      _MemberAnnouncementsPageState();
}

class _MemberAnnouncementsPageState extends State<MemberAnnouncementsPage> {
  late final AnnouncementService service;
  List<Announcement> announcements = const [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    service = AnnouncementService(accessToken: widget.accessToken ?? '');
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final result = await service.fetchPublished();
      if (mounted) setState(() => announcements = result);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(
      backgroundColor: deepMaroon,
      foregroundColor: appWhite,
      title: const Text(
        'Announcements',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      actions: [
        IconButton(onPressed: load, icon: const Icon(Icons.refresh_rounded)),
      ],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator(color: gold))
        : announcements.isEmpty
        ? const Center(
            child: Text(
              'No approved announcements yet.',
              style: TextStyle(color: appDark),
            ),
          )
        : RefreshIndicator(
            color: gold,
            onRefresh: load,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: announcements.length,
              itemBuilder: (context, index) =>
                  _AnnouncementCard(announcement: announcements[index]),
            ),
          ),
  );
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) => Card(
    color: appWhite,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: softGold),
    ),
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            announcement.title,
            style: const TextStyle(
              color: deepMaroon,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            announcement.body,
            style: const TextStyle(color: appDark, fontSize: 13, height: 1.35),
          ),
          const SizedBox(height: 10),
          const Text(
            'Approved announcement',
            style: TextStyle(
              color: burgundy,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
