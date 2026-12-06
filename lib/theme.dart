import 'package:flutter/material.dart';

/// PatternLearn — Editorial Ink থিম।
///
/// হালকা থিম: কাগজের মতো #F7F5F0 ব্যাকগ্রাউন্ড, কালি #0E1116,
/// প্রাইমারি কোবাল্ট #2563EB, CTA ভারমিলিয়ন #B91C1C।
/// ডার্ক থিম: #0E1116 ব্যাকগ্রাউন্ড, কোবাল্ট #1D4ED8।
/// ফন্ট: Sora (লাতিন/সংখ্যা) + Hind Siliguri (বাংলা ফলব্যাক)।
class AppTheme {
  static const Color paper = Color(0xFFF7F5F0);
  static const Color ink = Color(0xFF0E1116);
  static const Color cobalt = Color(0xFF2563EB);
  static const Color cobaltDark = Color(0xFF1D4ED8);
  static const Color vermilion = Color(0xFFB91C1C);

  static const String _fontFamily = 'Sora';
  static const List<String> _fontFallback = ['Hind Siliguri'];

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: cobalt,
        onPrimary: Colors.white,
        secondary: vermilion,
        surface: paper,
        onSurface: ink,
      ),
      scaffoldBackgroundColor: paper,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: vermilion,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: cobaltDark,
        onPrimary: Colors.white,
        secondary: vermilion,
        surface: ink,
        onSurface: paper,
      ),
      scaffoldBackgroundColor: ink,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      appBarTheme: const AppBarTheme(
        backgroundColor: ink,
        foregroundColor: paper,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF1A1F2A),
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: vermilion,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}
