import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const slate = Color(0xFF37474F);
  static const amber = Color(0xFFFFB300);
  static const background = Color(0xFFF3F5F6);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.slate,
      secondary: AppColors.amber,
    ),
    scaffoldBackgroundColor: AppColors.background,
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
