import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'HindSiliguri',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: AppColors.background,
        onSecondary: AppColors.onSurface,
        onSurface: AppColors.onSurface,
        onError: AppColors.onSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'HindSiliguri',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.surfaceLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.surfaceLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: const TextStyle(
          fontFamily: 'HindSiliguri',
          fontSize: 14,
          color: AppColors.onSurfaceMid,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'HindSiliguri',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'HindSiliguri'),
        displayMedium: TextStyle(fontFamily: 'HindSiliguri'),
        displaySmall: TextStyle(fontFamily: 'HindSiliguri'),
        headlineLarge: TextStyle(fontFamily: 'HindSiliguri'),
        headlineMedium: TextStyle(fontFamily: 'HindSiliguri'),
        headlineSmall: TextStyle(fontFamily: 'HindSiliguri'),
        titleLarge: TextStyle(fontFamily: 'HindSiliguri'),
        titleMedium: TextStyle(fontFamily: 'HindSiliguri'),
        titleSmall: TextStyle(fontFamily: 'HindSiliguri'),
        bodyLarge: TextStyle(fontFamily: 'HindSiliguri'),
        bodyMedium: TextStyle(fontFamily: 'HindSiliguri'),
        bodySmall: TextStyle(fontFamily: 'HindSiliguri'),
        labelLarge: TextStyle(fontFamily: 'HindSiliguri'),
        labelMedium: TextStyle(fontFamily: 'HindSiliguri'),
        labelSmall: TextStyle(fontFamily: 'HindSiliguri'),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
