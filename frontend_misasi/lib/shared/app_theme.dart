import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

final misasiTheme = ThemeData(
  useMaterial3: true,
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: misasiMaroon,
        brightness: Brightness.light,
      ).copyWith(
        primary: misasiMaroon,
        onPrimary: Colors.white,
        secondary: misasiGold,
        onSecondary: misasiMaroonDark,
        surface: misasiCream,
        onSurface: misasiMaroonDark,
        outline: misasiBorder,
        error: misasiError,
      ),
  primaryColor: misasiMaroon,
  scaffoldBackgroundColor: appBackground,
  fontFamily: 'Arial',
  appBarTheme: const AppBarTheme(
    backgroundColor: deepMaroon,
    foregroundColor: appWhite,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: deepMaroon,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
    titleTextStyle: TextStyle(
      color: appWhite,
      fontFamily: 'Arial',
      fontSize: 20,
      fontWeight: FontWeight.w800,
    ),
    elevation: 0,
    surfaceTintColor: Colors.transparent,
  ),
  cardTheme: const CardThemeData(
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
  ),
  dividerTheme: const DividerThemeData(color: misasiBorder),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: deepMaroon,
    indicatorColor: gold,
    indicatorShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => TextStyle(
        color: states.contains(WidgetState.selected) ? gold : appWhite,
        fontWeight: FontWeight.w700,
        fontSize: 10,
      ),
    ),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      return IconThemeData(
        color: states.contains(WidgetState.selected) ? deepMaroon : appWhite,
      );
    }),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: appWhite,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: const BorderSide(color: misasiBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: const BorderSide(color: misasiMaroon, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: const BorderSide(color: misasiError),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: const BorderSide(color: misasiError, width: 1.5),
    ),
    labelStyle: const TextStyle(color: appDark),
    floatingLabelStyle: const TextStyle(color: burgundy),
  ),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: deepMaroon,
    contentTextStyle: TextStyle(color: appWhite),
  ),
);
