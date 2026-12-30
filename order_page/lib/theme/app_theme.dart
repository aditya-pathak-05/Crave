import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Natural, functional Material 3 theme for CRAVE.
///
/// DM Sans carries almost the entire interface for effortless scanning and
/// fast ordering; Playfair Display is reserved sparingly for the brand mark
/// and subtle editorial moments so the app feels authentic rather than ornate.
abstract final class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.burgundy,
      brightness: Brightness.light,
      primary: AppColors.burgundy,
      onPrimary: AppColors.canvas,
      primaryContainer: AppColors.burgundyTint,
      onPrimaryContainer: AppColors.burgundy,
      secondary: AppColors.earthBrown,
      onSecondary: AppColors.canvas,
      secondaryContainer: AppColors.warmWhite,
      onSecondaryContainer: AppColors.nearBlack,
      tertiary: AppColors.mutedTaupe,
      surface: AppColors.canvas,
      onSurface: AppColors.nearBlack,
      onSurfaceVariant: AppColors.earthBrown,
      outline: AppColors.mutedTaupe,
      outlineVariant: AppColors.hairline,
    );

    final textTheme = TextTheme(
      displaySmall: GoogleFonts.playfairDisplay(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.4,
        color: AppColors.nearBlack,
      ),
      headlineMedium: GoogleFonts.dmSans(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: AppColors.nearBlack,
      ),
      headlineSmall: GoogleFonts.dmSans(
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
        color: AppColors.nearBlack,
      ),
      titleLarge: GoogleFonts.dmSans(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
        color: AppColors.nearBlack,
      ),
      titleMedium: GoogleFonts.dmSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.1,
        color: AppColors.nearBlack,
      ),
      titleSmall: GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: AppColors.nearBlack,
      ),
      bodyLarge: GoogleFonts.dmSans(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.nearBlack,
      ),
      bodyMedium: GoogleFonts.dmSans(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: AppColors.earthBrown,
      ),
      bodySmall: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.3,
        color: AppColors.mutedText,
      ),
      labelLarge: GoogleFonts.dmSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: AppColors.nearBlack,
      ),
      labelMedium: GoogleFonts.dmSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: AppColors.earthBrown,
      ),
      labelSmall: GoogleFonts.dmSans(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
        color: AppColors.mutedText,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.nearBlack,
        contentTextStyle: GoogleFonts.dmSans(
          color: AppColors.warmWhite,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
    );
  }
}
