import 'package:flutter/material.dart';

/// Centralized design tokens. No Material 3 purple — custom palette
/// inspired by dawn/dusk gradients so it doesn't look like Play Store apps.
class AppColors {
  static const Color background = Color(0xFF0E1A2B);
  static const Color surface = Color(0xFF16263D);
  static const Color surfaceAlt = Color(0xFF1F324F);
  static const Color accent = Color(0xFFE9C46A); // warm gold
  static const Color accentSoft = Color(0xFFB58A3B);
  static const Color success = Color(0xFF7DBE9C);
  static const Color danger = Color(0xFFE07A5F);
  static const Color textPrimary = Color(0xFFF1ECE0);
  static const Color textMuted = Color(0xFF8FA0B8);
  static const Color divider = Color(0xFF233657);
  static const Gradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B3556), Color(0xFF2A1B3D)],
  );
}

class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 26;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppTheme {
  static ThemeData build() {
    const baseTextColor = AppColors.textPrimary;
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.surface,
        primary: AppColors.accent,
        secondary: AppColors.success,
        error: AppColors.danger,
        onPrimary: Color(0xFF1A1306),
        onSurface: AppColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: baseTextColor,
          fontSize: 32,
          fontWeight: FontWeight.w300,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          color: baseTextColor,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: baseTextColor,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
        bodyLarge: TextStyle(color: baseTextColor, fontSize: 15, height: 1.4),
        bodyMedium: TextStyle(color: baseTextColor, fontSize: 14, height: 1.4),
        bodySmall: TextStyle(color: AppColors.textMuted, fontSize: 12),
        labelLarge: TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          letterSpacing: 1.4,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerColor: AppColors.divider,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    );
  }
}