import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF111315),
    primaryColor: const Color(0xFFB8860B),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFB8860B),
      secondary: Color(0xFF8B0000),
      surface: Color(0xFF1B1E22),
    ),
    textTheme: GoogleFonts.cinzelTextTheme().copyWith(
      bodyMedium: GoogleFonts.inter(color: Colors.white70),
      bodyLarge: GoogleFonts.inter(color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1B1E22),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF16191C),
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.cinzel(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
