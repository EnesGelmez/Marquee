import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Marquee typography: Cormorant Garamond (cinematic display) + DM Sans (clean UI).
// Cormorant evokes film festival posters; DM Sans keeps interfaces crisp.
abstract final class AppTypography {
  // ── Cormorant Garamond — Display ──────────────────────────────────────────
  static TextStyle displayLarge({Color? color}) => GoogleFonts.cormorantGaramond(
        fontSize: 42,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.5,
        height: 1.1,
        color: color,
      );

  static TextStyle displayMedium({Color? color}) => GoogleFonts.cormorantGaramond(
        fontSize: 34,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.3,
        height: 1.15,
        color: color,
      );

  static TextStyle displaySmall({Color? color}) => GoogleFonts.cormorantGaramond(
        fontSize: 28,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: color,
      );

  // ── DM Sans — Headlines ───────────────────────────────────────────────────
  static TextStyle headlineLarge({Color? color}) => GoogleFonts.dmSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.25,
        color: color,
      );

  static TextStyle headlineMedium({Color? color}) => GoogleFonts.dmSans(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
        color: color,
      );

  static TextStyle headlineSmall({Color? color}) => GoogleFonts.dmSans(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.1,
        height: 1.3,
        color: color,
      );

  // ── DM Sans — Titles ──────────────────────────────────────────────────────
  static TextStyle titleLarge({Color? color}) => GoogleFonts.dmSans(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
        color: color,
      );

  static TextStyle titleMedium({Color? color}) => GoogleFonts.dmSans(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: color,
      );

  static TextStyle titleSmall({Color? color}) => GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.4,
        color: color,
      );

  // ── DM Sans — Body ────────────────────────────────────────────────────────
  static TextStyle bodyLarge({Color? color}) => GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  // ── DM Sans — Labels ──────────────────────────────────────────────────────
  static TextStyle labelLarge({Color? color}) => GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.4,
        color: color,
      );

  static TextStyle labelMedium({Color? color}) => GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        height: 1.4,
        color: color,
      );

  static TextStyle labelSmall({Color? color}) => GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        height: 1.4,
        color: color,
      );

  // ── Overline ──────────────────────────────────────────────────────────────
  static TextStyle overline({Color? color}) => GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        height: 1.4,
        color: color,
      );

  // ── Build full Flutter TextTheme from above ───────────────────────────────
  static TextTheme buildTextTheme(Color primary, Color secondary, Color tertiary) =>
      TextTheme(
        displayLarge:  AppTypography.displayLarge(color: primary),
        displayMedium: AppTypography.displayMedium(color: primary),
        displaySmall:  AppTypography.displaySmall(color: primary),
        headlineLarge: AppTypography.headlineLarge(color: primary),
        headlineMedium:AppTypography.headlineMedium(color: primary),
        headlineSmall: AppTypography.headlineSmall(color: primary),
        titleLarge:    AppTypography.titleLarge(color: primary),
        titleMedium:   AppTypography.titleMedium(color: primary),
        titleSmall:    AppTypography.titleSmall(color: secondary),
        bodyLarge:     AppTypography.bodyLarge(color: primary),
        bodyMedium:    AppTypography.bodyMedium(color: secondary),
        bodySmall:     AppTypography.bodySmall(color: tertiary),
        labelLarge:    AppTypography.labelLarge(color: primary),
        labelMedium:   AppTypography.labelMedium(color: secondary),
        labelSmall:    AppTypography.labelSmall(color: tertiary),
      );
}
