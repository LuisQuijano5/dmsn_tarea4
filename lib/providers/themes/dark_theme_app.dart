import 'package:flutter/material.dart';

class DarkThemeApp {
  static ThemeData get theme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF121417), 
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFE2B05E), 
        secondary: Color(0xFF8E9AAF), 
        surface: Color(0xFF1E2125),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E2125),
        labelStyle: const TextStyle(color: Color(0xFFE2B05E)),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white10),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFFE2B05E), width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFFECEFF4), fontSize: 16),
        displayMedium: TextStyle(color: Color(0xFFE2B05E), fontWeight: FontWeight.bold),
      ),
    );
  }
}