import 'package:flutter/material.dart';

class AppTheme {
  // Classic Egyptian Legal Theme with Professional Design Tokens
  static const Color primaryGold = Color(0xFFC59B27);
  static const Color mahoganyDark = Color(0xFF1F120D);
  static const Color mahoganyCard = Color(0xFF2A1913);
  static const Color mahoganySurface = Color(0xFF352219);
  static const Color navyDeep = Color(0xFF101820);
  static const Color creamBackground = Color(0xFFF7F4EE);
  
  // Semantic UI Tokens (Required for Stage 2)
  static const Color successGreen = Color(0xFF2E7D32);
  static const Color warningOrange = Color(0xFFED6C02);
  static const Color dangerRed = Color(0xFFD32F2F);
  static const Color accentRed = Color(0xFFD32F2F);
  static const Color infoBlue = Color(0xFF0288D1);
  
  static const Color textDark = Color(0xFF2C2C2C);
  static const Color textMuted = Color(0xFFB0A8A0);
  static const Color onHero = Color(0xFFFFF8EC);
  static const Color secondarySteel = Color(0xFF4A5568);

  static const double cardRadius = 12.0;
  static const double pagePadding = 16.0;

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF2A1913), Color(0xFF1F120D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: mahoganyDark,
      primaryColor: primaryGold,
      colorScheme: const ColorScheme.dark(
        primary: primaryGold,
        secondary: primaryGold,
        surface: mahoganyCard,
        error: dangerRed,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: primaryGold,
          fontFamily: 'Cairo',
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: onHero,
          fontFamily: 'Cairo',
        ),
        bodyLarge: TextStyle(fontSize: 15, color: onHero, fontFamily: 'Cairo'),
        bodyMedium: TextStyle(fontSize: 13, color: textMuted, fontFamily: 'Cairo'),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: mahoganyDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: primaryGold,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'Cairo',
        ),
        iconTheme: IconThemeData(color: primaryGold),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGold,
        foregroundColor: mahoganyDark,
      ),
    );
  }

  static ThemeData get dark => light;
}
