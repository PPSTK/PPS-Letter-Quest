import 'package:flutter/material.dart';

/// Brand colors and child-friendly visual theme for Prism Premier School (PPS).
class PpsTheme {
  PpsTheme._();

  // Core PPS Brand Palette
  static const Color maroon = Color(0xFF7A0C15);
  static const Color maroonDark = Color(0xFF56060D);
  static const Color maroonLight = Color(0xFFA01B26);
  static const Color gold = Color(0xFFD4A42B);
  static const Color goldBright = Color(0xFFF4C430);
  static const Color goldSoft = Color(0xFFFFF1C1);

  // Supporting Warm & Child-Friendly Palette
  static const Color cream = Color(0xFFFFF9F0);
  static const Color creamCard = Color(0xFFFFFDF9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF2E1518);
  static const Color mutedInk = Color(0xFF6B4C4F);

  // Spectrum Cheerful Accents
  static const Color sky = Color(0xFF29B6F6);
  static const Color mint = Color(0xFF43A047);
  static const Color sunny = Color(0xFFFB8C00);
  static const Color berry = Color(0xFFEC407A);
  static const Color lavender = Color(0xFF8E24AA);
  static const Color teal = Color(0xFF00897B);

  static const List<Color> cardPalette = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00897B),
    Color(0xFFEC407A),
    Color(0xFF5E35B1),
  ];

  static Color colorForLetter(String letter) {
    final index = letter.codeUnitAt(0) - 'A'.codeUnitAt(0);
    return cardPalette[index.abs() % cardPalette.length];
  }

  /// Clean, standard font styles for Letter Matching (advanced font invariance)
  /// without distorting recognizable capital letter shapes.
  static TextStyle letterStyle({
    required double size,
    Color color = ink,
    FontWeight weight = FontWeight.w800,
    int fontVariant = 0,
  }) {
    switch (fontVariant % 3) {
      case 1:
        return TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          fontFamily: 'serif',
          height: 1.05,
        );
      case 2:
        return TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: color,
          fontFamily: 'monospace',
          height: 1.05,
        );
      default:
        return TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          fontFamily: 'sans-serif',
          height: 1.05,
        );
    }
  }

  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: maroon,
        primary: maroon,
        secondary: gold,
        surface: cream,
      ),
      scaffoldBackgroundColor: cream,
      appBarTheme: const AppBarTheme(
        backgroundColor: maroon,
        foregroundColor: white,
        centerTitle: true,
        elevation: 0,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll(true),
        trackVisibility: const WidgetStatePropertyAll(true),
        interactive: true,
        thickness: const WidgetStatePropertyAll(12),
        radius: const Radius.circular(8),
        thumbColor: WidgetStatePropertyAll(maroon.withValues(alpha: 0.7)),
        trackColor: WidgetStatePropertyAll(goldSoft.withValues(alpha: 0.75)),
        trackBorderColor: WidgetStatePropertyAll(gold.withValues(alpha: 0.45)),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: mutedInk,
        ),
      ),
    );
  }
}
