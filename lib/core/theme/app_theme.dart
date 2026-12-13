import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF22283D);
  static const action = Color(0xFF3ECBDC);
  static const accent = Color(0xFFFFE600);
  static const danger = Color(0xFFB01030);
}

class AppTheme {
  static ThemeData darkTheme() {
    final colorScheme = ColorScheme.dark(
      surface: AppColors.background,
      primary: AppColors.action,
      secondary: AppColors.accent,
      error: AppColors.danger,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF1E2334),
        elevation: 8.0,
        margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 0.0),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontFamily: 'Inter'),
        bodyMedium: TextStyle(color: Colors.white70, fontFamily: 'Inter'),
        titleLarge: TextStyle(color: Colors.white, fontFamily: 'Montserrat'),
      ),
      useMaterial3: true,
    );
  }
}
