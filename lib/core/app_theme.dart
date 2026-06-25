// =============================================================================
// app_theme.dart
// -----------------------------------------------------------------------------
// Centralized theme and design system for the State Management Demo app.
// All colors, text styles, and spacing constants live here so that every
// page stays visually consistent without repeating magic numbers.
// =============================================================================

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Color Palette
// ---------------------------------------------------------------------------
/// Brand colors used across the app. Grouped into one namespace for easy import.
class AppColors {
  AppColors._(); // Prevent instantiation — static-only class.

  // -- Backgrounds --
  static const Color background = Color(0xFF0D0F14);
  static const Color surface = Color(0xFF161B25);
  static const Color surfaceVariant = Color(0xFF1E2535);
  static const Color card = Color(0xFF1A2030);

  // -- Accent gradient colors per state-management technique --

  // Built-in Flutter techniques
  static const Color setStateStart = Color(0xFF6C63FF);  // Purple-blue
  static const Color setStateEnd = Color(0xFF48C6EF);    // Cyan

  static const Color inheritedStart = Color(0xFFFF6B6B); // Coral red
  static const Color inheritedEnd = Color(0xFFFFE66D);   // Warm yellow

  static const Color notifierStart = Color(0xFF43E97B); // Mint green
  static const Color notifierEnd = Color(0xFF38F9D7);   // Teal

  static const Color valueNotifierStart = Color(0xFFFA709A); // Pink
  static const Color valueNotifierEnd = Color(0xFFFEE140);   // Gold

  // Package-based techniques
  static const Color providerStart = Color(0xFF0061FF);  // Royal blue
  static const Color providerEnd   = Color(0xFF60EFFF);  // Sky cyan

  static const Color blocStart = Color(0xFF8E2DE2);      // Deep violet
  static const Color blocEnd   = Color(0xFF4A00E0);      // Indigo

  static const Color riverpodStart = Color(0xFF00B09B);  // Teal green
  static const Color riverpodEnd   = Color(0xFF96C93D);  // Lime

  static const Color getxStart = Color(0xFFFF416C);      // Hot pink-red
  static const Color getxEnd   = Color(0xFFFF4B2B);      // Orange-red

  static const Color mobxStart = Color(0xFFFF8008);      // Orange
  static const Color mobxEnd   = Color(0xFFFFC837);      // Amber

  static const Color reduxStart = Color(0xFF764BA2);     // Purple
  static const Color reduxEnd   = Color(0xFF667EEA);     // Periwinkle

  // -- Text --
  static const Color textPrimary = Color(0xFFF0F4FF);
  static const Color textSecondary = Color(0xFF8A94A6);
  static const Color textHint = Color(0xFF4A5568);

  // -- Utility --
  static const Color divider = Color(0xFF2D3748);
  static const Color error = Color(0xFFFF6B6B);
  static const Color success = Color(0xFF43E97B);
}

// ---------------------------------------------------------------------------
// App Theme
// ---------------------------------------------------------------------------
/// Returns the global [ThemeData] used by [MaterialApp].
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,

    // -- Color Scheme (Material 3) --
    colorScheme: const ColorScheme.dark(
      primary: AppColors.setStateStart,
      secondary: AppColors.notifierStart,
      surface: AppColors.surface,
      error: AppColors.error,
    ),

    // -- AppBar --
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),

    // -- Drawer --
    drawerTheme: const DrawerThemeData(
      backgroundColor: AppColors.surface,
    ),

    // -- Text --
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 64,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 28,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 16,
        height: 1.6,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 14,
        height: 1.6,
      ),
      labelSmall: TextStyle(
        color: AppColors.textHint,
        fontSize: 12,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w500,
      ),
    ),

    // -- Floating Action Button --
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.setStateStart,
      foregroundColor: Colors.white,
      elevation: 4,
    ),

    // -- Divider --
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
    ),
  );
}

// ---------------------------------------------------------------------------
// Gradient Helpers
// ---------------------------------------------------------------------------
/// Returns a [LinearGradient] for the given technique's accent pair.
LinearGradient techniqueGradient(Color start, Color end) {
  return LinearGradient(
    colors: [start, end],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
