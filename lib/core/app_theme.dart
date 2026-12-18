import 'package:flutter/material.dart';

/// الهوية البصرية لهذا التطبيق (مولَّدة من مصنع التطبيقات). الألوان تُقرأ من الثيم فقط.
/// Mood: authoritative Egyptian legal gold on dark mahogany
class AppTheme {
  AppTheme._();

  static const double cardRadius = 10;
  static const double pagePadding = 18;
  static const Color onHero = Colors.white;

  static const Color _seed = Color(0xFFC59B27);
  static const Color _secondary = Color(0xFF3A5978);
  static const Color _tertiary = Color(0xFFD32F2F);
  static const Color _lightBg = Color(0xFFFAF8F5);
  static const Color _lightCard = Color(0xFFFEFEFD);
  static const Color _lightBorder = Color(0xFFE7E4DA);
  static const Color _darkBg = Color(0xFF19150B);
  static const Color _darkCard = Color(0xFF272214);
  static const Color _darkBorder = Color(0xFF3E3723);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [_seed, _secondary],
  );

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? _darkBg : _lightBg;
    final card = isDark ? _darkCard : _lightCard;
    final border = isDark ? _darkBorder : _lightBorder;
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness).copyWith(
      secondary: _secondary,
      tertiary: _tertiary,
      surface: bg,
      outlineVariant: border,
    );
    final baseText = ThemeData(brightness: brightness, useMaterial3: true)
        .textTheme
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
    final text = baseText.copyWith(
      titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.4),
      titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.4),
      bodyLarge: baseText.bodyLarge?.copyWith(height: 1.6),
      bodyMedium: baseText.bodyMedium?.copyWith(height: 1.6),
      labelMedium: baseText.labelMedium?.copyWith(fontWeight: FontWeight.w600),
    );
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: border),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: text,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bg,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: scheme.primary, width: 1.6)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: buttonShape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: buttonShape,
          side: BorderSide(color: border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        labelTextStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        side: BorderSide(color: border),
        shape: const StadiumBorder(),
      ),
      dividerTheme: DividerThemeData(color: border, space: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
