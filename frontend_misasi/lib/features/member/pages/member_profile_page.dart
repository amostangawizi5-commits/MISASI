import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../services/member_directory_service.dart';

class MemberProfilePage extends StatelessWidget {
  const MemberProfilePage({required this.member, super.key});

  final DirectoryMember member;

  @override
  Widget build(BuildContext context) {
    final initial = member.name.trim().isEmpty ? '?' : member.name.trim()[0];
    final hasGallery = member.galleryUrls?.isNotEmpty == true;
    return Scaffold(
      backgroundColor: appWhite,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 236,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [gold, softGold],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(32),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: CircleAvatar(
                      radius: 19,
                      backgroundColor: appWhite,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: deepMaroon,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => _message(
                            context,
                            'Contact feature inakuja hivi karibuni.',
                          ),
                          icon: const Icon(
                            Icons.shopping_bag_outlined,
                            color: deepMaroon,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _message(
                            context,
                            'Profile imeongezwa kwenye favorites.',
                          ),
                          icon: const Icon(
                            Icons.favorite_border_rounded,
                            color: deepMaroon,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: -57,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 116,
                        height: 116,
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: appWhite,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          backgroundColor: softGold,
                          backgroundImage: member.photoUrl == null
                              ? null
                              : NetworkImage(member.photoUrl!),
                          child: member.photoUrl == null
                              ? Text(
                                  initial.toUpperCase(),
                                  style: const TextStyle(
                                    color: deepMaroon,
                                    fontSize: 40,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 70),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          member.name.toUpperCase(),
                          style: const TextStyle(
                            color: appDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      if (member.username?.isNotEmpty == true)
                        Text(
                          '@${member.username}',
                          style: const TextStyle(
                            color: deepMaroon,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.roles.isEmpty
                        ? 'MG2021 Member'
                        : member.roles.join(' • '),
                    style: const TextStyle(color: appDark, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _StatusChip(
                        icon: member.isOnline == true
                            ? Icons.circle
                            : Icons.circle_outlined,
                        label: member.isOnline == true ? 'Online' : 'Offline',
                        color: member.isOnline == true ? misasiMaroon : appDark,
                      ),
                      if (_hasText(member.location)) ...[
                        const SizedBox(width: 8),
                        _StatusChip(
                          icon: Icons.location_on_outlined,
                          label: member.location!,
                          color: deepMaroon,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_hasText(member.currentActivity))
                    _ProfileSection(
                      title: 'Current activity',
                      icon: Icons.bolt_rounded,
                      child: Text(
                        member.currentActivity!,
                        style: const TextStyle(color: appDark, fontSize: 13),
                      ),
                    ),
                  _ProfileSection(
                    title: 'My story',
                    icon: Icons.auto_stories_outlined,
                    child: Text(
                      _hasText(member.story)
                          ? member.story!
                          : (_hasText(member.bio)
                                ? member.bio!
                                : 'Member huyu bado hajaweka story kwenye profile.'),
                      style: const TextStyle(
                        color: appDark,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (member.interests?.isNotEmpty == true)
                    _ProfileSection(
                      title: 'Interests & hobbies',
                      icon: Icons.interests_outlined,
                      child: Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: [
                          for (final interest in member.interests!)
                            _InterestChip(label: interest),
                        ],
                      ),
                    ),
                  if (hasGallery)
                    _ProfileSection(
                      title: 'Photos & gallery',
                      icon: Icons.photo_library_outlined,
                      child: SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: member.galleryUrls!.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, index) => ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              member.galleryUrls![index],
                              width: 82,
                              height: 82,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  _ProfileSection(
                    title: 'Community',
                    icon: Icons.people_alt_outlined,
                    child: Row(
                      children: [
                        _CountStat(
                          label: 'Friends',
                          count: member.friendsCount,
                        ),
                        const SizedBox(width: 30),
                        _CountStat(
                          label: 'Followers',
                          count: member.followersCount,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _message(
                            context,
                            'Message feature inakuja hivi karibuni.',
                          ),
                          icon: const Icon(Icons.chat_bubble_outline, size: 17),
                          label: const Text('Message'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _message(
                            context,
                            'Contact feature inakuja hivi karibuni.',
                          ),
                          icon: const Icon(Icons.call_outlined, size: 17),
                          label: const Text('Contact'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _hasText(String? value) => value?.trim().isNotEmpty == true;

  static void _message(BuildContext context, String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: softGold.withValues(alpha: .42),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.icon,
    required this.child,
  });
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 15),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: softGold)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: burgundy, size: 17),
            const SizedBox(width: 7),
            Text(
              title,
              style: const TextStyle(
                color: appDark,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        child,
      ],
    ),
  );
}

class _InterestChip extends StatelessWidget {
  const _InterestChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(label, style: const TextStyle(color: deepMaroon, fontSize: 10)),
    backgroundColor: softGold.withValues(alpha: .35),
    side: BorderSide.none,
    visualDensity: VisualDensity.compact,
  );
}

class _CountStat extends StatelessWidget {
  const _CountStat({required this.label, required this.count});
  final String label;
  final int? count;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        count?.toString() ?? '—',
        style: const TextStyle(
          color: deepMaroon,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: appDark, fontSize: 11)),
    ],
  );
}
