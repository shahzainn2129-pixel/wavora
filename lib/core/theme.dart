import 'package:flutter/material.dart';

/// Monochrome palette taken from the reference design.
abstract final class AppColors {
  static const ink = Color(0xFF151B26);
  static const grey = Color(0xFF8A909B);
  static const faint = Color(0xFFC9CDD4);
  static const line = Color(0xFFEDEEF1);
  static const soft = Color(0xFFF5F6F8);
  static const white = Colors.white;
  static const online = Color(0xFF3FA66A); // subtle status dot only
  static const shadow = Color(0x0F101828);
}

ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.white,
    secondary: AppColors.ink,
    surface: AppColors.white,
    onSurface: AppColors.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.white,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
    }),
    inputDecorationTheme: const InputDecorationTheme(
      hintStyle: TextStyle(color: AppColors.faint, fontSize: 14),
      labelStyle: TextStyle(color: AppColors.grey, fontSize: 14),
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.line)),
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.ink)),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.ink,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
