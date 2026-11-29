import 'package:flutter/material.dart';

class FolioColors {
  static const Color primary = Color(0xFF3B5BFF);
  static const Color primaryLight = Color(0xFF849BFF);
  static const Color positive = Color(0xFF12B76A);
  static const Color negative = Color(0xFFF04438);
  static const Color warning = Color(0xFFF79009);
  static const Color purple = Color(0xFF7A5AF8);

  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightSubtext = Color(0xFF64748B);

  static const Color darkBg = Color(0xFF0B0F19);
  static const Color darkCard = Color(0xFF131A29);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkText = Color(0xFFF8FAFC);
  static const Color darkSubtext = Color(0xFF94A3B8);
}

class FolioTheme {
  static const String fontFamily = 'PlusJakartaSans';

  static const TextStyle tabularBase = TextStyle(
    fontFamily: fontFamily,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: Brightness.light,
      scaffoldBackgroundColor: FolioColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: FolioColors.primary,
        surface: FolioColors.lightCard,
        error: FolioColors.negative,
      ),
      cardTheme: CardThemeData(
        color: FolioColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: FolioColors.lightBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: FolioColors.lightBg,
        foregroundColor: FolioColors.lightText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: _textTheme(FolioColors.lightText, FolioColors.lightSubtext),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: FolioColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: FolioColors.primary,
        surface: FolioColors.darkCard,
        error: FolioColors.negative,
      ),
      cardTheme: CardThemeData(
        color: FolioColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: FolioColors.darkBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: FolioColors.darkBg,
        foregroundColor: FolioColors.darkText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      textTheme: _textTheme(FolioColors.darkText, FolioColors.darkSubtext),
    );
  }

  static TextTheme _textTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        color: primary,
        letterSpacing: -0.5,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: primary,
        letterSpacing: -0.3,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        color: secondary,
      ),
    );
  }
}
