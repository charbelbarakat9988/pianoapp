import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const bg = Color(0xFF0B0F17);
  static const card = Color(0xFF111827);
  static const card2 = Color(0xFF0F172A);
  static const line = Color(0xFF243244);
  static const text = Color(0xFFE5E7EB);
  static const subtext = Color(0xFF9CA3AF);

  static const accent = Color(0xFF6D28D9); // purple
  static const accent2 = Color(0xFF06B6D4); // cyan
  static const good = Color(0xFF22C55E);
  static const bad = Color(0xFFEF4444);

  static ThemeData get darkTheme {
    return ThemeData(
      scaffoldBackgroundColor: bg,
      brightness: Brightness.dark,
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: text,
        displayColor: text,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: card2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: line),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
