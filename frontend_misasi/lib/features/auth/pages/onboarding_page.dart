import 'package:flutter/material.dart';

import '../../../shared/app_colors.dart';
import '../../../shared/app_localizations.dart';
import '../../../shared/language_picker.dart';
import '../../../shared/mg2021_logo.dart';
import 'login_page.dart';
import '../../member/member_shell.dart';

const _onboardingBlue = deepMaroon;
const _onboardingBlueDark = burgundy;
const _onboardingYellow = gold;
const _onboardingSky = softGold;

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({this.openLogin = false, super.key});

  final bool openLogin;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  @override
  void initState() {
    super.initState();
    if (widget.openLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Future<void>.delayed(const Duration(milliseconds: 120), () {
          if (mounted) showLoginSheet(context);
        });
      });
    }
  }

  void finish() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const MemberShell()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _onboardingBlue,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 650;
          return Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(
                child: CustomPaint(painter: _OnboardingBackgroundPainter()),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: .12,
                  child: Image.asset(
                    mg2021BackgroundAsset,
                    fit: BoxFit.cover,
                    cacheWidth: (constraints.maxWidth * 2).round(),
                    cacheHeight: (constraints.maxHeight * 2).round(),
                  ),
                ),
              ),
              Positioned(
                top: 16,
                left: 18,
                child: InkWell(
                  onTap: () => showLanguagePicker(context),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.language_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          appLocale.value.languageCode == 'en'
                              ? 'English'
                              : 'Kiswahili',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white70,
                          size: 15,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: compact ? 32 : 50,
                right: -18,
                left: constraints.maxWidth * .23,
                height: compact ? 310 : 365,
                child: ClipPath(
                  clipper: _HeroClipper(),
                  child: Container(
                    color: _onboardingSky,
                    padding: const EdgeInsets.fromLTRB(28, 20, 30, 36),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .82),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [
                            BoxShadow(
                              color: deepMaroon,
                              blurRadius: 22,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Mg2021Logo(width: 190, height: 96),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 21,
                right: 18,
                bottom: compact ? 21 : 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hello!',
                      style: TextStyle(
                        color: softGold,
                        fontSize: 31,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context).t('ready_mg'),
                      style: TextStyle(
                        color: _onboardingYellow,
                        fontSize: 34,
                        height: .98,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'One place for your group',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 112,
                      height: 42,
                      child: ElevatedButton(
                        onPressed: finish,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _onboardingYellow,
                          foregroundColor: _onboardingBlueDark,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppLocalizations.of(context).t('continue'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(width: 5),
                            Icon(Icons.arrow_forward_rounded, size: 15),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _HeroClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(size.width * .44, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.cubicTo(
      size.width * .68,
      size.height * .88,
      size.width * .34,
      size.height * .63,
      size.width * .18,
      size.height * .44,
    );
    path.cubicTo(
      size.width * .05,
      size.height * .28,
      size.width * .21,
      size.height * .10,
      size.width * .44,
      0,
    );
    return path..close();
  }

  @override
  bool shouldReclip(covariant _HeroClipper oldClipper) => false;
}

class _OnboardingBackgroundPainter extends CustomPainter {
  const _OnboardingBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _onboardingBlueDark;
    canvas.drawCircle(
      Offset(size.width * .13, size.height * .65),
      size.width * .52,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * .98, size.height * .93),
      size.width * .32,
      Paint()..color = _onboardingBlue,
    );
  }

  @override
  bool shouldRepaint(covariant _OnboardingBackgroundPainter oldDelegate) =>
      false;
}
