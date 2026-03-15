import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF080808),
      colorScheme: ColorScheme.dark(
        primary: Colors.greenAccent,
        surface: const Color(0xFF121212),
        secondary: Colors.greenAccent.withAlpha(204),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 290, // Increased height for a more modern, spacious feel
        titleTextStyle: TextStyle(
          fontFamily: 'PlayfairDisplay',
          fontSize: 28, // Slightly larger font size
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 1.0,
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
          size: 28,
        ),
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme.copyWith(
          displayLarge: const TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
          headlineMedium: const TextStyle(
            fontFamily: 'PlayfairDisplay',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyLarge: const TextStyle(
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF121212),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
      ),
    );
  }
}
