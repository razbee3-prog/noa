import 'package:flutter/material.dart';

// ─── Colors ───────────────────────────────────────────────────────────────────
// Consolidated from 17 scattered literals → 12 semantic tokens
abstract class NoaColors {
  // Brand
  static const primary = Color(0xFF6366F1);
  static const primaryLight = Color(0xFF8B5CF6);
  static const primarySurface = Color(0xFFEEF2FF); // active item highlight

  // Backgrounds & surfaces
  static const background = Colors.white;
  static const surface = Color(0xFFF3F4F6); // bubbles, chips, cards
  static const surfaceMuted = Color(0xFFF9FAFB); // settings bg, input fill

  // Borders
  static const border = Color(0xFFE5E7EB);
  static const borderLight = Color(0xFFF3F4F6); // card outlines on light bg

  // Text
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const textTertiary = Color(0xFF9CA3AF);
  static const textBody = Color(0xFF4B5563);

  // Semantic
  static const error = Color(0xFFEF4444);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const warningSurface = Color(0xFFFEF3C7);
  static const info = Color(0xFF3B82F6);

  // State
  static const disabled = Color(0xFFD1D5DB);
}

// ─── Spacing (4px grid) ───────────────────────────────────────────────────────
// Consolidated from 15 arbitrary values → 6 tokens
abstract class NoaSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

// ─── Border Radius ────────────────────────────────────────────────────────────
// Consolidated from 11 values → 4 tokens
abstract class NoaRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;
  static const full = 999.0;

  // Shortcuts for BoxDecoration
  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get fullAll => BorderRadius.circular(full);
}

// ─── Typography ───────────────────────────────────────────────────────────────
abstract class NoaTypography {
  static const heading = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: NoaColors.textPrimary,
    height: 1.2,
  );

  static const title = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: NoaColors.textPrimary,
  );

  static const body = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: NoaColors.textPrimary,
    height: 1.4,
  );

  static const caption = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: NoaColors.textSecondary,
  );
}

// ─── Shadows ──────────────────────────────────────────────────────────────────
abstract class NoaShadows {
  // Subtle card shadow
  static const card = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  // Elevated elements (modals, drawers)
  static const elevated = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}

// ─── App Theme ────────────────────────────────────────────────────────────────
ThemeData noaTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: NoaColors.primary),
    scaffoldBackgroundColor: NoaColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: NoaColors.background,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: NoaColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: NoaColors.textPrimary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: NoaColors.primary,
        disabledBackgroundColor: NoaColors.disabled,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: NoaRadius.fullAll,
        ),
        elevation: 0,
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: NoaColors.border,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(NoaRadius.sm)),
      ),
    ),
  );
}
