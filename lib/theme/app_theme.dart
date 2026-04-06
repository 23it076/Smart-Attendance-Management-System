import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralized design tokens for Smart Attendance App (Deep Space & Electric Cyan UI/UX).
class AppTheme {
  AppTheme._();

  // ─── Deep Space & Electric Cyan Theme ────────────────────────────────
  // Deep Space dark background and surfaces
  static const Color backgroundSpace = Color(0xFF050814);
  static const Color surfaceSpace = Color(0xFF0F172A);
  static const Color primaryGradientStart = Color(0xFF0A0F24);
  static const Color primaryGradientEnd = AppTheme.textWhite;

  // Electric Cyan for actions/highlights
  static const Color accentCyan = Color(0xFF00E5FF);  
  static const Color accentCyanVariant = Color(0xFF06B6D4);
  
  // ─── Text Colors ────────────────────────────────────
  static const Color textWhite = AppTheme.backgroundSpace;
  static const Color textSubtle = Color(0xFF94A3B8);
  
  // ─── Status ───────────────────────────────────────────────────
  static const Color successGreen = Color(0xFF10B981);
  static const Color errorRed = Color(0xFFEF4444);

  // ─── Shadows ──────────────────────────────────────────────────
  static List<BoxShadow> get glowingShadow => [
        BoxShadow(
          color: accentCyan.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.5),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ];

  // ─── Shape ──────────────────────────────────────────────────
  static const double cardRadius = 24.0;
  static const double buttonRadius = 30.0;
  static const double inputRadius = 16.0;

  // ─── Theme Data ──────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.outfitTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentCyan,
        primary: accentCyan,
        secondary: accentCyanVariant,
        surface: surfaceSpace,
        error: errorRed,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: backgroundSpace,
      textTheme: baseTextTheme.copyWith(
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(
          color: textWhite,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          color: textWhite,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          color: textWhite,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          color: textWhite,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: textWhite),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: textSubtle),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          color: backgroundSpace,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
        color: surfaceSpace,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textWhite,
          letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: textWhite),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: accentCyan,
          foregroundColor: backgroundSpace,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSpace.withOpacity(0.5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: textSubtle.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: BorderSide(color: textSubtle.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: accentCyan, width: 2.0),
        ),
        labelStyle: const TextStyle(color: textSubtle),
        floatingLabelStyle: const TextStyle(color: accentCyan, fontWeight: FontWeight.w600),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceSpace,
        contentTextStyle: const TextStyle(color: textWhite),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: accentCyan, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceSpace,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: backgroundSpace,
        selectedItemColor: accentCyan,
        unselectedItemColor: textSubtle,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.outfit(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentCyan,
        foregroundColor: backgroundSpace,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
        ),
      ),
    );
  }
}
