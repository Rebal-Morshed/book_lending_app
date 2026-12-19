
import 'package:flutter/material.dart';

class AdminTheme {
  // Primary colors
  static const Color primary = Color(0xFF2E5E4E);
  static const Color sidebar = Color(0xFF193E34);
  static const Color sidebarActive = Color(0xFF386652);

  // Background colors
  static const Color background = Color(0xFFF5F7F6);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFDCE4DE);

  // Text colors
  static const Color textPrimary = Color(0xFF20352C);
  static const Color textSecondary = Color(0xFF738078);

  // Status colors
  static const Color success = Color(0xFF397557);
  static const Color warning = Color(0xFFC8A25B);
  static const Color error = Color(0xFFD9534F);
  static const Color info = Color(0xFF467FA9);

  // Application theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        surface: surface,
        error: error,
      ),

      dividerColor: border,

      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: textPrimary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: textSecondary,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}
