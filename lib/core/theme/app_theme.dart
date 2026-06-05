import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Colors.purpleAccent,
        secondary: Colors.pinkAccent,
        surface: Color(0xFF0C0A14),    // Base surface color
        surfaceContainer: Color(0xFF1E1B29), // Panel container color
        onPrimary: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFF0C0A14),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0C0A14),
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: Colors.purpleAccent,
        thumbColor: Colors.purpleAccent,
        overlayColor: Colors.purpleAccent,
      ),
    );
  }
}
