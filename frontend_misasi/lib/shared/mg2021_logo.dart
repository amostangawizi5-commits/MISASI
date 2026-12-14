import 'package:flutter/material.dart';

/// Brand assets used inside the Flutter UI.
const mg2021LogoAsset = 'assets/images/applogo.png';
const mg2021BackgroundAsset = 'assets/backgrounds/backgroundimageofapp.png';
// The launcher artwork is clipped by LauncherPage so its square source does
// not show sharp corners inside the rounded brand container.
const mg2021LauncherLogoAsset = 'assets/images/app_icon.png';

class Mg2021Logo extends StatelessWidget {
  const Mg2021Logo({this.width = 132, this.height = 54, super.key});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      mg2021LogoAsset,
      width: width,
      height: height,
      cacheWidth: (width * dpr).round().clamp(1, 1024).toInt(),
      cacheHeight: (height * dpr).round().clamp(1, 1024).toInt(),
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'MG2021 logo',
    );
  }
}
