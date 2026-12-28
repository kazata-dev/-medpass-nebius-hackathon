import 'package:flutter/material.dart';

class AppTheme {
  // Warna Identiti MedPass
  static const Color primaryTeal = Color(0xFF0D9488);
  static const Color primaryNavy = Color(0xFF0F172A);
  static const Color actionGreen =
      Color(0xFF15803D); // Kontras tinggi untuk butang SUDAH MAKAN
  static const Color alertRed = Color(0xFFB91C1C); // Amaran alahan ubat
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color backgroundSoft = Color(0xFFF8FAFC);
  static const Color textDark = Color(0xFF111827);

  static ThemeData get highContrastTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: backgroundSoft,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        primary: primaryTeal,
        secondary: primaryNavy,
        error: alertRed,
        surface: surfaceWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceWhite,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textDark,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(
              double.infinity, 68), // Sasaran sentuhan selamat warga emas
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}
