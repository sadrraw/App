import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFFFF5F7);
  static const Color lightPink = Color(0xFFFDE6EE);
  static const Color softPink = Color(0xFFF5C8D4);
  static const Color primary = Color(0xFFA81A40);
  static const Color textDark = Color(0xFF2B1A22);
  static const Color card = Color(0xFFFFFFFF);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Vazirmatn',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
    ),
    scaffoldBackgroundColor: AppColors.background,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.textDark,
      displayColor: AppColors.textDark,
    ),
  );
}
