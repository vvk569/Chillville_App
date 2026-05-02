import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

const _serif  = 'PlayfairDisplay';
const _sans   = 'Lato';

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: _sans,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.cta,
      secondary: AppColors.sage,
      brightness: Brightness.light,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: Colors.transparent,
  );

  return base.copyWith(
    // ── App bar ─────────────────────────────────────────────────────────────
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: const TextStyle(
        fontFamily: _serif,
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
    ),

    // ── Text theme (serif headings, sans body) ───────────────────────────────
    textTheme: base.textTheme.copyWith(
      // Display
      displayLarge: const TextStyle(
        fontFamily: _serif,
        fontSize: 40,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
        height: 1.1,
      ),
      displayMedium: const TextStyle(
        fontFamily: _serif,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
        height: 1.15,
      ),
      // Headlines (serif)
      headlineLarge: const TextStyle(
        fontFamily: _serif,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.2,
        height: 1.2,
      ),
      headlineMedium: const TextStyle(
        fontFamily: _serif,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.25,
      ),
      headlineSmall: const TextStyle(
        fontFamily: _serif,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        height: 1.3,
      ),
      // Titles (sans)
      titleLarge: const TextStyle(
        fontFamily: _sans,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.1,
      ),
      titleMedium: const TextStyle(
        fontFamily: _sans,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.1,
      ),
      titleSmall: const TextStyle(
        fontFamily: _sans,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.2,
      ),
      // Body (sans)
      bodyLarge: const TextStyle(
        fontFamily: _sans,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.6,
      ),
      bodyMedium: const TextStyle(
        fontFamily: _sans,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
        height: 1.6,
      ),
      bodySmall: const TextStyle(
        fontFamily: _sans,
        fontSize: 12,
        fontWeight: FontWeight.w300,
        color: AppColors.textMuted,
        height: 1.5,
      ),
      // Labels
      labelLarge: const TextStyle(
        fontFamily: _sans,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: 0.3,
      ),
      labelMedium: const TextStyle(
        fontFamily: _sans,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.4,
      ),
      labelSmall: const TextStyle(
        fontFamily: _sans,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 0.6,
      ),
    ),

    // ── Elevated button ──────────────────────────────────────────────────────
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.cta,
        foregroundColor: AppColors.ctaFg,
        disabledBackgroundColor: AppColors.textLight,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 28),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        elevation: 0,
        shadowColor: Colors.transparent,
        textStyle: const TextStyle(
          fontFamily: _sans,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    ),

    // ── Text button ──────────────────────────────────────────────────────────
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.cta,
        textStyle: const TextStyle(
          fontFamily: _sans,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),

    // ── Bottom nav ───────────────────────────────────────────────────────────
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFFFFFAF6),
      selectedItemColor: AppColors.tabActive,
      unselectedItemColor: AppColors.tabInactive,
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(
        fontFamily: _sans,
        fontWeight: FontWeight.w700,
        fontSize: 11,
        letterSpacing: 0.2,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: _sans,
        fontWeight: FontWeight.w400,
        fontSize: 11,
      ),
    ),

    // ── Inputs ───────────────────────────────────────────────────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceWarm,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.cta, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.dangerText, width: 1.5),
      ),
      hintStyle: const TextStyle(
        fontFamily: _sans,
        color: AppColors.textLight,
        fontWeight: FontWeight.w300,
      ),
    ),

    // ── Divider ──────────────────────────────────────────────────────────────
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
    ),

    // ── Chip ─────────────────────────────────────────────────────────────────
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.primaryLight,
      selectedColor: AppColors.cta,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      labelStyle: const TextStyle(
        fontFamily: _sans,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
