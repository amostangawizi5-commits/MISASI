import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';

const memberForest = misasiMaroonDark;
const memberGreen = misasiMaroon;
const memberRed = misasiGold;
const memberMuted = misasiMuted;

class MemberSectionTitle extends StatelessWidget {
  const MemberSectionTitle(this.title, {this.action, super.key});
  final String title;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        title,
        style: const TextStyle(
          color: memberForest,
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
      const Spacer(),
      if (action != null)
        TextButton(
          onPressed: action,
          child: const Text(
            'View all',
            style: TextStyle(
              color: memberGreen,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ],
  );
}

class MemberStatCard extends StatelessWidget {
  const MemberStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    super.key,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: deepMaroon, blurRadius: 15, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: memberForest,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(color: memberMuted, fontSize: 10)),
        ],
      ),
    ),
  );
}

class MemberEventTile extends StatelessWidget {
  const MemberEventTile({
    required this.title,
    required this.date,
    required this.location,
    super.key,
  });
  final String title;
  final String date;
  final String location;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: misasiBorder),
    ),
    child: Row(
      children: [
        Container(
          width: 50,
          height: 54,
          decoration: BoxDecoration(
            color: misasiMaroonLight,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.event_available_rounded, color: memberGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: memberForest,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                date,
                style: const TextStyle(
                  color: memberRed,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                location,
                style: const TextStyle(color: memberMuted, fontSize: 10),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: memberMuted),
      ],
    ),
  );
}
