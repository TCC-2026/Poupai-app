import 'package:flutter/material.dart';

class AppColors {
  // Dark Mode Colors
  static const Color bgDark = Color(0xFF0B0D14);
  static const Color cardDark = Color(0xFF132235);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardInput = Color(0xFF161B22);
  static const Color fieldBg = Color(0xFF151921);
  static const Color modalSurfaceDark = Color(0xFF1E1E1E);
  static const Color modalCardDark = Color(0xFF252525);
  static const Color textPrimaryDark = Colors.white;
  static const Color textSecondaryDark = Colors.white54;
  static const Color textTertiaryDark = Colors.white38;

  // Light Mode Colors
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color cardLight = Colors.white;
  static const Color surfaceLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);

  // Shared / Brand Colors
  static const Color primary = Color(0xFF00E676);
  static const Color positive = Color(0xFF00E676);
  static const Color negative = Color(0xFFFF4D6D);
  static const Color actionEdit = Color(0xFFFF9800);
  static const Color whatsapp = Color(0xFF25D366);

  // Getters para retrocompatibilidade
  static Color get bg => bgDark;
  static Color get textPrimary => textPrimaryDark;
  static Color get textSecondary => textSecondaryDark;
  static Color get textTertiary => textTertiaryDark;

  // Theme Generation helper
  static ThemeData getTheme(bool isDark) {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primary,
      scaffoldBackgroundColor: isDark ? bgDark : bgLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        onPrimary: isDark ? bgDark : Colors.white,
        surface: isDark ? cardDark : cardLight,
        onSurface: isDark ? textPrimaryDark : textPrimaryLight,
        onSurfaceVariant: isDark ? textSecondaryDark : textSecondaryLight,
        error: negative,
      ),
      cardTheme: CardThemeData(
        color: isDark ? cardDark : cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(color: isDark ? textPrimaryDark : textPrimaryLight),
        bodyMedium: TextStyle(color: isDark ? textPrimaryDark : textPrimaryLight),
        labelMedium: TextStyle(color: isDark ? textSecondaryDark : textSecondaryLight),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? bgDark : bgLight,
        foregroundColor: isDark ? textPrimaryDark : textPrimaryLight,
        elevation: 0,
      ),
    );
  }
}
