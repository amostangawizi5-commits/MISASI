import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../widgets/member_widgets.dart';

class MemberEventsPage extends StatelessWidget {
  const MemberEventsPage({this.onBack, super.key});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: appBackground,
    appBar: AppBar(
      backgroundColor: deepMaroon,
      leading: IconButton(
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: appWhite),
      ),
      title: const Text(
        'Matukio',
        style: TextStyle(color: appWhite, fontWeight: FontWeight.w800),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Karibu kwenye matukio ya MG2021',
          style: TextStyle(color: memberMuted, fontSize: 12),
        ),
        const SizedBox(height: 16),
        const MemberEventTile(
          title: 'Mkutano wa kikundi',
          date: 'Jumamosi, 24 Aug • 10:00 AM',
          location: 'MG2021 Community Hall',
        ),
        const MemberEventTile(
          title: 'Sports & wellness day',
          date: 'Jumapili, 01 Sep • 08:00 AM',
          location: 'Uhuru Grounds',
        ),
        const MemberEventTile(
          title: 'Annual general meeting',
          date: 'Jumamosi, 14 Sep • 09:00 AM',
          location: 'MG2021 Community Hall',
        ),
      ],
    ),
  );
}
