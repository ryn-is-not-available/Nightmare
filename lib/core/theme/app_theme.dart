import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.void_black,
      colorScheme: const ColorScheme.dark(
        surface:      AppColors.surface,
        primary:      AppColors.bloodRed,
        onSurface:    AppColors.offWhite,
        onPrimary:    AppColors.offWhite,
      ),

      // ── Typography ──────────────────────────────────────────────────
      textTheme: TextTheme(
        // App title / hero text — spaced sans-serif
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 36,
          fontWeight: FontWeight.w300,
          letterSpacing: 6,
          color: AppColors.offWhite,
        ),
        // Card story title — serif, weighted
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: AppColors.offWhite,
        ),
        // Story body — readable serif, generous line height
        bodyLarge: GoogleFonts.merriweather(
          fontSize: 16,
          fontWeight: FontWeight.w300,
          letterSpacing: 0.2,
          height: 1.85,
          color: AppColors.offWhite,
        ),
        // Labels / metadata — clean sans-serif
        labelSmall: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          letterSpacing: 2.5,
          color: AppColors.mutedText,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 1.8,
          color: AppColors.mutedText,
        ),
      ),

      // ── App Bar ─────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.void_black,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor:           Colors.transparent,
          statusBarIconBrightness:  Brightness.light,
          systemNavigationBarColor: AppColors.void_black,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: 3,
          color: AppColors.mutedText,
        ),
      ),

      // ── Divider ─────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.cardBorder,
        thickness: 0.5,
        space: 0,
      ),

      // ── Page Transitions ─────────────────────────────────────────────
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS:     CupertinoPageTransitionsBuilder(),
        },
      ),

      useMaterial3: true,
    );
  }
}