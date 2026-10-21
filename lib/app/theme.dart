import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF090B0B);
  static const surface = Color(0xFF121616);
  static const surfaceRaised = Color(0xFF191E1D);
  static const textPrimary = Color(0xFFF2F3EE);
  static const textSecondary = Color(0xFF929A95);
  static const accent = Color(0xFFA7C957);
  static const outline = Color(0xFF2A312E);
}

abstract final class AppTheme {
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.background,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      outline: AppColors.outline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: colorScheme,
      fontFamily: 'sans-serif',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 54,
          fontWeight: FontWeight.w700,
          height: 1,
          letterSpacing: -2,
        ),
        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.2,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
