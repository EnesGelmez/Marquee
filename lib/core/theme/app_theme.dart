import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

// Central theme factory — produces cinematic light & dark ThemeData.
abstract final class AppTheme {
  static ThemeData light() => _build(isDark: false);
  static ThemeData dark()  => _build(isDark: true);

  static ThemeData _build({required bool isDark}) {
    final bg        = isDark ? AppColors.darkBackground      : AppColors.lightBackground;
    final surface   = isDark ? AppColors.darkSurface         : AppColors.lightSurface;
    final surfaceVar= isDark ? AppColors.darkSurfaceVariant  : AppColors.lightSurfaceVariant;
    final border    = isDark ? AppColors.darkBorder          : AppColors.lightBorder;
    final accent    = isDark ? AppColors.accentDark          : AppColors.accentLight;
    final textPri   = isDark ? AppColors.textPrimaryDark     : AppColors.textPrimaryLight;
    final textSec   = isDark ? AppColors.textSecondaryDark   : AppColors.textSecondaryLight;
    final textTert  = isDark ? AppColors.textTertiaryDark    : AppColors.textTertiaryLight;

    final colorScheme = ColorScheme(
      brightness:            isDark ? Brightness.dark : Brightness.light,
      primary:               accent,
      onPrimary:             Colors.white,
      primaryContainer:      accent.withValues(alpha: 0.12),
      onPrimaryContainer:    accent,
      secondary:             surfaceVar,
      onSecondary:           textPri,
      secondaryContainer:    surfaceVar,
      onSecondaryContainer:  textSec,
      tertiary:              AppColors.starGold,
      onTertiary:            Colors.white,
      surface:               surface,
      onSurface:             textPri,
      surfaceContainerHighest: surfaceVar,
      error:                 AppColors.error,
      onError:               Colors.white,
      outline:               border,
      outlineVariant:        border.withValues(alpha: 0.5),
      shadow:                Colors.black,
      scrim:                 Colors.black,
      inverseSurface:        isDark ? AppColors.lightSurface : AppColors.darkSurface,
      onInverseSurface:      isDark ? AppColors.textPrimaryLight : AppColors.textPrimaryDark,
      inversePrimary:        isDark ? AppColors.accentLight : AppColors.accentDark,
    );

    return ThemeData(
      useMaterial3:  true,
      colorScheme:   colorScheme,
      scaffoldBackgroundColor: bg,
      textTheme:     AppTypography.buildTextTheme(textPri, textSec, textTert),

      appBarTheme: AppBarTheme(
        backgroundColor:   bg,
        foregroundColor:   textPri,
        elevation:         0,
        scrolledUnderElevation: 0,
        centerTitle:       false,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: AppTypography.headlineMedium(color: textPri),
        toolbarHeight:  60,
      ),

      cardTheme: CardThemeData(
        color:         surface,
        elevation:     0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        margin:        EdgeInsets.zero,
        clipBehavior:  Clip.antiAlias,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor:   accent,
          foregroundColor:   Colors.white,
          elevation:         0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x3l,
            vertical:   AppSpacing.lg,
          ),
          shape: const StadiumBorder(),
          textStyle: AppTypography.labelLarge(),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: AppTypography.labelLarge(color: accent),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical:   AppSpacing.sm,
          ),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          textStyle: AppTypography.labelLarge(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.x3l,
            vertical:   AppSpacing.lg,
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled:            true,
        fillColor:         surfaceVar,
        border: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide:   BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide:   BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.inputRadius,
          borderSide:   BorderSide(color: accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical:   AppSpacing.md,
        ),
        hintStyle: AppTypography.bodyMedium(color: textTert),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor:       surface,
        modalBackgroundColor:  surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
        showDragHandle:        false,
        elevation:             0,
      ),

      dividerTheme: DividerThemeData(
        color:      border,
        thickness:  0.5,
        space:      0,
      ),

      chipTheme: ChipThemeData(
        backgroundColor:      surfaceVar,
        selectedColor:        accent.withValues(alpha: 0.15),
        labelStyle:           GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w500),
        side:                 BorderSide(color: border),
        padding:              const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: const StadiumBorder(),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurfaceHigh : AppColors.textPrimaryLight,
        contentTextStyle: AppTypography.bodyMedium(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor:  surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        elevation: 0,
      ),

      popupMenuTheme: PopupMenuThemeData(
        color:     surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: border),
        ),
        textStyle: AppTypography.bodyMedium(color: textPri),
      ),
    );
  }
}
