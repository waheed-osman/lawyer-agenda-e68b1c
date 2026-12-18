import 'package:flutter/material.dart';

class AppTheme {
  static const double pagePadding = 16.0;

  static const Color primaryGold = Color(0xFFC59B27);
  static const Color mahoganyDark = Color(0xFF1A120B);
  static const Color mahoganyCard = Color(0xFF2C221E);
  static const Color mahoganySurface = Color(0xFF231A15);
  static const Color accentRed = Color(0xFFD32F2F);
  static const Color textMuted = Color(0xFFB0BEC5);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: mahoganyDark,
        primaryColor: primaryGold,
        colorScheme: const ColorScheme.dark(
          primary: primaryGold,
          secondary: primaryGold,
          surface: mahoganySurface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: mahoganyCard,
          foregroundColor: primaryGold,
          elevation: 0,
        ),
      );

  static ThemeData get dark => light;
}
