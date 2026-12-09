import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF0B1437);
  static const coral = Color(0xFFFF6B6B);
  static const violet = Color(0xFF7C5CFF);
  static const sun = Color(0xFFFFC857);
  static const mint = Color(0xFF3DDBB5);
  static const cream = Color(0xFFFFF4E6);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.navy,
      colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.violet, brightness: Brightness.dark),
    );
