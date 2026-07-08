import 'package:flutter/material.dart';

/// Central color palette. Each feature gets its own accent color
/// so the app doesn't feel monochrome, while everything still
/// anchors back to the blood-red primary brand color.
class AppColors {
  static const primary = Color(0xFFD32F2F); // blood red
  static const primaryDark = Color(0xFFB71C1C);
  static const accent = Color(0xFFFF6B6B);
  static const success = Color(0xFF2E7D32);
  static const warning = Color(0xFFF9A825);

  // Feature accent colors (used on dashboard cards, icons, chips)
  static const donorBlue = Color(0xFF1E88E5);
  static const requestOrange = Color(0xFFF4511E);
  static const searchTeal = Color(0xFF00897B);
  static const hospitalPurple = Color(0xFF8E24AA);
  static const historyAmber = Color(0xFFFFB300);
  static const notifyIndigo = Color(0xFF3949AB);
  static const settingsGrey = Color(0xFF546E7A);

  static const gradientStart = Color(0xFFD32F2F);
  static const gradientEnd = Color(0xFFFF6B6B);
}

class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFFAFAFA),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
  );
}
