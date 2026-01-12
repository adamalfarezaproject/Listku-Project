import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Poppins',

    // ===== COLOR SCHEME (SOFT BLUE LIKE DESIGN) =====
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF5B6CFF),        // 🔵 biru soft (utama)
      secondary: Color(0xFFEEF0FF),      // biru sangat muda
      background: Colors.white,
      surface: Colors.white,
      onPrimary: Colors.white,
      onSecondary: Color(0xFF5B6CFF),
      onBackground: Color(0xFF111827),
      onSurface: Color(0xFF111827),
    ),

    scaffoldBackgroundColor: Colors.white,

    // ===== APP BAR =====
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Color(0xFF111827),
      centerTitle: true,
    ),

    // ===== ELEVATED BUTTON (NEXT / GET STARTED) =====
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFFEEF0FF), // 🔹 soft background
        foregroundColor: Color(0xFF5B6CFF),
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          vertical: 16,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // ===== TEXT BUTTON (SKIP) =====
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Color(0xFF5B6CFF),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
    ),

    // ===== TEXT THEME =====
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Color(0xFF111827),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.6,
        color: Color(0xFF6B7280),
      ),
    ),
  );
}
