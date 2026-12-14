import 'dart:async';

import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_localizations.dart';
import '../../../shared/mg2021_logo.dart';
import '../../auth/pages/login_page.dart';
import '../../auth/pages/register_page.dart';

Future<void> showRegistrationSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: deepMaroon.withValues(alpha: .54),
      builder: (_) => const _RegistrationSheet(),
    );

class _RegistrationSheet extends StatefulWidget {
  const _RegistrationSheet();

  @override
  State<_RegistrationSheet> createState() => _RegistrationSheetState();
}

class _RegistrationSheetState extends State<_RegistrationSheet> {
  Timer? timer;
  int imageIndex = 0;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => setState(() => imageIndex = (imageIndex + 1) % 4),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 430,
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    child: Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 92,
            child: _MovingRegistrationPictures(index: imageIndex),
          ),
        ),
        Positioned(
          top: 17,
          right: 17,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: appBackground,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close_rounded, color: appDark, size: 18),
            ),
          ),
        ),
        Positioned(
          top: 38,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: misasiGold,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  '!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 111,
          left: 20,
          right: 20,
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context).t('no_account'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: misasiMaroonDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).t('register_now'),
                style: TextStyle(color: appDark, fontSize: 10),
              ),
              const SizedBox(height: 21),
              SizedBox(
                width: 138,
                height: 36,
                child: ElevatedButton(
                  onPressed: () => _openRegister(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: deepMaroon,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).t('register'),
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => _openLogin(context),
                style: TextButton.styleFrom(
                  foregroundColor: appDark,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text.rich(
                  TextSpan(
                    text: '${AppLocalizations.of(context).t('have_account')} ',
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).t('login'),
                        style: const TextStyle(
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void _openRegister(BuildContext context) {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) showRegisterSheet(context);
    });
  }

  void _openLogin(BuildContext context) {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) showLoginSheet(context);
    });
  }
}

class _MovingRegistrationPictures extends StatelessWidget {
  const _MovingRegistrationPictures({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 650),
    child: Row(
      key: ValueKey(index),
      children: List.generate(4, (picture) {
        final shifted = (picture + index) % 4;
        final colors = [
          misasiMaroonLight,
          misasiGoldLight,
          appBackground,
          softGold,
        ];
        return Expanded(
          child: Transform.translate(
            offset: Offset((shifted - 1.5) * 4, 0),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: colors[shifted],
                borderRadius: BorderRadius.circular(14),
              ),
              child: Opacity(
                opacity: .42,
                child: const Mg2021Logo(width: 72, height: 48),
              ),
            ),
          ),
        );
      }),
    ),
  );
}
