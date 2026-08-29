import 'package:flutter/material.dart';

// Semantic color tokens for Marquee's cinematic aesthetic.
// Light mode: warm cream + dusty accents. Dark mode: charcoal + cinematic depths.
abstract final class AppColors {
  // ── Light Surface ─────────────────────────────────────────────────────────
  static const lightBackground     = Color(0xFFFAF8F4);
  static const lightSurface        = Color(0xFFFFFFFF);
  static const lightSurfaceVariant = Color(0xFFF3EFE8);
  static const lightSurfaceHigh    = Color(0xFFEBE5DC);
  static const lightBorder         = Color(0xFFE4DDD3);

  // ── Dark Surface ──────────────────────────────────────────────────────────
  static const darkBackground      = Color(0xFF18181F);
  static const darkSurface         = Color(0xFF1E1E27);
  static const darkSurfaceVariant  = Color(0xFF25252F);
  static const darkSurfaceHigh     = Color(0xFF2C2C38);
  static const darkBorder          = Color(0xFF33333F);

  // ── Brand Accent ──────────────────────────────────────────────────────────
  static const accentLight         = Color(0xFF7B6CF6); // Dusty lavender
  static const accentDark          = Color(0xFF9D8DF8); // Slightly brighter for dark

  // ── Text ──────────────────────────────────────────────────────────────────
  static const textPrimaryLight    = Color(0xFF1C1C2E);
  static const textSecondaryLight  = Color(0xFF6B6B7B);
  static const textTertiaryLight   = Color(0xFF9B9BAA);

  static const textPrimaryDark     = Color(0xFFF0EEF8);
  static const textSecondaryDark   = Color(0xFFA8A8BC);
  static const textTertiaryDark    = Color(0xFF6B6B7B);

  // ── Status ────────────────────────────────────────────────────────────────
  static const success             = Color(0xFF6AB187);
  static const warning             = Color(0xFFE4A96E);
  static const error               = Color(0xFFE47070);

  // ── Star Rating ───────────────────────────────────────────────────────────
  static const starGold            = Color(0xFFD4A027);

  // ── Collection Color Palette (12 muted, cinematic tones) ──────────────────
  static const List<Color> collectionPalette = [
    Color(0xFFB08A8A), // Dusty Rose
    Color(0xFF9080C0), // Dusty Lavender
    Color(0xFF7A9E7C), // Muted Sage
    Color(0xFFC49A6A), // Warm Amber
    Color(0xFF6A98B4), // Dusty Blue
    Color(0xFFCC7A5E), // Muted Coral
    Color(0xFF5C9C9A), // Dusty Teal
    Color(0xFFB46050), // Warm Terracotta
    Color(0xFFC4B07A), // Pale Gold
    Color(0xFF6A6CAA), // Soft Indigo
    Color(0xFFC07488), // Dusty Pink
    Color(0xFF7A9870), // Warm Green
  ];

  // ── Gradient Helpers ──────────────────────────────────────────────────────
  static LinearGradient backdropGradient(bool isDark) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [Colors.transparent, const Color(0xCC18181F), const Color(0xFF18181F)]
            : [Colors.transparent, const Color(0xCCFAF8F4), const Color(0xFFFAF8F4)],
        stops: const [0.0, 0.6, 1.0],
      );

  static LinearGradient cardOverlay(Color baseColor) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          baseColor.withValues(alpha: 0.15),
          baseColor.withValues(alpha: 0.05),
        ],
      );
}
