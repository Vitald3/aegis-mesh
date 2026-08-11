import 'package:flutter/material.dart';

abstract final class AegisColors {
  static const background = Color(0xFF07100F);
  static const surface = Color(0xFF0D1917);
  static const surfaceHigh = Color(0xFF14231F);
  static const mint = Color(0xFF96F7C5);
  static const cyan = Color(0xFF5EE7F2);
  static const amber = Color(0xFFFFCF6E);
  static const danger = Color(0xFFFF6B6B);
  static const textPrimary = Color(0xFFF2F8F5);
  static const textMuted = Color(0xFF8DA39B);
  static const border = Color(0xFF21362F);
}

abstract final class AegisTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AegisColors.mint,
      brightness: Brightness.dark,
      surface: AegisColors.surface,
      error: AegisColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AegisColors.background,
      colorScheme: scheme,
      fontFamily: 'sans-serif',
      dividerColor: AegisColors.border,
      cardTheme: const CardThemeData(
        color: AegisColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AegisColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AegisColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AegisColors.border),
        ),
      ),
    );
  }
}
