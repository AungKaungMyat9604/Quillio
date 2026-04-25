import 'package:flutter/material.dart';

/// Modern Soft UI / Deep Contrast UI tokens (user-provided).
class AppTheme {
  AppTheme._();

  // Light
  static const Color lightPrimary = Color(0xFF6366F1);
  static const Color lightPrimaryVariant = Color(0xFF4F46E5);
  static const Color lightSecondary = Color(0xFF14B8A6);
  static const Color lightAccent = Color(0xFFF59E0B);
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimaryText = Color(0xFF0F172A);
  static const Color lightSecondaryText = Color(0xFF64748B);
  static const Color lightHintText = Color(0xFF94A3B8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightInputBackground = Color(0xFFF1F5F9);
  static const Color lightSuccess = Color(0xFF22C55E);
  static const Color lightError = Color(0xFFEF4444);
  static const Color lightWarning = Color(0xFFF59E0B);

  // Dark
  static const Color darkPrimary = Color(0xFF818CF8);
  static const Color darkPrimaryVariant = Color(0xFF6366F1);
  static const Color darkSecondary = Color(0xFF2DD4BF);
  static const Color darkAccent = Color(0xFFFBBF24);
  static const Color darkBackground = Color(0xFF020617);
  static const Color darkSurface = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF111827);
  static const Color darkPrimaryText = Color(0xFFF1F5F9);
  static const Color darkSecondaryText = Color(0xFF94A3B8);
  static const Color darkHintText = Color(0xFF64748B);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color darkInputBackground = Color(0xFF0F172A);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkError = Color(0xFFF87171);
  static const Color darkWarning = Color(0xFFFBBF24);

  static InputDecorationTheme _inputTheme({
    required Color fill,
    required Color border,
    required Color hint,
    required Color text,
    required Color secondaryText,
  }) {
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: border),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: fill,
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: BorderSide(color: text, width: 1.4),
      ),
      errorBorder: outline.copyWith(
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      hintStyle: TextStyle(color: hint),
      labelStyle: TextStyle(color: secondaryText),
      floatingLabelStyle: TextStyle(color: text),
      isDense: true,
    );
  }

  static TextTheme _applyTextColors(
    TextTheme base, {
    required Color primary,
    required Color secondary,
  }) {
    return base.apply(
      bodyColor: primary,
      displayColor: primary,
    ).copyWith(
          bodyMedium: base.bodyMedium?.copyWith(color: primary),
          bodySmall: base.bodySmall?.copyWith(color: secondary),
        );
  }

  static ThemeData light() {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: lightPrimary,
      onPrimary: Colors.white,
      secondary: lightSecondary,
      onSecondary: Colors.white,
      error: lightError,
      onError: Colors.white,
      surface: lightSurface,
      onSurface: lightPrimaryText,
    ).copyWith(
      outline: lightBorder,
      outlineVariant: lightBorder,
      surfaceContainerHighest: lightInputBackground,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: lightPrimaryText,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: _inputTheme(
        fill: lightInputBackground,
        border: lightBorder,
        hint: lightHintText,
        text: lightPrimaryText,
        secondaryText: lightSecondaryText,
      ),
      dividerTheme: const DividerThemeData(color: lightBorder, thickness: 1),
      textTheme: _applyTextColors(
        ThemeData.light().textTheme,
        primary: lightPrimaryText,
        secondary: lightSecondaryText,
      ),
      cardTheme: CardThemeData(
        color: lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: lightBorder),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: lightAccent,
        foregroundColor: lightPrimaryText,
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: darkPrimary,
      onPrimary: darkBackground,
      secondary: darkSecondary,
      onSecondary: darkBackground,
      error: darkError,
      onError: darkBackground,
      surface: darkSurface,
      onSurface: darkPrimaryText,
    ).copyWith(
      outline: darkBorder,
      outlineVariant: darkBorder,
      surfaceContainerHighest: darkInputBackground,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkSurface,
        foregroundColor: darkPrimaryText,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: _inputTheme(
        fill: darkInputBackground,
        border: darkBorder,
        hint: darkHintText,
        text: darkPrimaryText,
        secondaryText: darkSecondaryText,
      ),
      dividerTheme: const DividerThemeData(color: darkBorder, thickness: 1),
      textTheme: _applyTextColors(
        ThemeData.dark().textTheme,
        primary: darkPrimaryText,
        secondary: darkSecondaryText,
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: darkAccent,
        foregroundColor: darkBackground,
      ),
    );
  }
}
