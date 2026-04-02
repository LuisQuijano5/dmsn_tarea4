import 'package:flutter/material.dart';

class LightThemeApp {
  static ThemeData get theme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: const Color(0xFFF9F7F2),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF2C3E50), 
        secondary: Color(0xFFD4A373), 
        surface: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF0EDE5),
        labelStyle: const TextStyle(color: Color(0xFF2C3E50)),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black12),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Color(0xFF2C3E50), width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFF2C3E50), fontSize: 16),
        displayMedium: TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.bold),
      ),
    );
  }
}