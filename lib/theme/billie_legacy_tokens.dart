import 'package:billtracker/theme/billie_page_transitions.dart';
import 'package:billtracker/theme/billie_compat.dart';
import 'package:billtracker/theme/billr_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Thin “glassy” card edge: white at 5% — reads as a highlight rim on dark cards without new hues.
BorderSide get billieCardGlassBorderSide =>
    BorderSide(color: Colors.white.withValues(alpha: 0.05), width: 1);

/// Reusable soft shadows so cards feel layered, not flat.
class AppShadows {
  /// Low-opacity purple glow reads “premium” on dark backgrounds without harsh black fog.
  static const List<BoxShadow> cardPurple = [
    BoxShadow(
      color: Color(0x337C3AED),
      blurRadius: 28,
      offset: Offset(0, 14),
      spreadRadius: -4,
    ),
    BoxShadow(
      color: Color(0x42000000),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];
}

/// Spacing / radii — extra padding keeps finance layouts calm under cognitive load.
class AppDimens {
  static const radiusLg = 24.0;
  static const radiusMd = 20.0;
  static const paddingScreen = 22.0;
  static const cardPadding = 20.0;
}

const double _kHeadingLetterTight = -0.5;

/// Hero currency: Plus Jakarta extrabold so the dashboard “left” figure anchors the screen.
TextStyle billieHeroNumberStyle({
  required double fontSize,
  required Color color,
  FontWeight weight = FontWeight.w800,
}) {
  return GoogleFonts.plusJakartaSans(
    fontSize: fontSize,
    fontWeight: weight,
    color: color,
    height: 1.05,
    letterSpacing: _kHeadingLetterTight,
  );
}

/// Material 3 theme: composed from [buildAppTheme] plus Billie form/list polish until all UI matches export.
ThemeData buildBillieTheme() {
  final base = buildAppTheme().copyWith(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: BillieFadeSlideTransitionsBuilder(),
        TargetPlatform.iOS: BillieFadeSlideTransitionsBuilder(),
        TargetPlatform.macOS: BillieFadeSlideTransitionsBuilder(),
        TargetPlatform.linux: BillieFadeSlideTransitionsBuilder(),
        TargetPlatform.windows: BillieFadeSlideTransitionsBuilder(),
      },
    ),
  );

  final pjs = GoogleFonts.plusJakartaSansTextTheme(base.textTheme);
  final textTheme = pjs.copyWith(
    displayLarge: GoogleFonts.plusJakartaSans(
      fontSize: 36,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      height: 1.05,
      letterSpacing: _kHeadingLetterTight,
    ),
    displayMedium: GoogleFonts.plusJakartaSans(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: _kHeadingLetterTight,
    ),
    displaySmall: GoogleFonts.plusJakartaSans(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: _kHeadingLetterTight,
    ),
    headlineLarge: GoogleFonts.plusJakartaSans(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      letterSpacing: _kHeadingLetterTight,
    ),
    headlineMedium: GoogleFonts.plusJakartaSans(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      letterSpacing: _kHeadingLetterTight,
    ),
    headlineSmall: GoogleFonts.plusJakartaSans(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      letterSpacing: _kHeadingLetterTight,
    ),
    titleLarge: GoogleFonts.plusJakartaSans(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      letterSpacing: _kHeadingLetterTight,
    ),
    titleMedium: GoogleFonts.plusJakartaSans(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    titleSmall: GoogleFonts.plusJakartaSans(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    bodyLarge: GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
      height: 1.4,
    ),
    bodyMedium: GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
      height: 1.4,
    ),
    bodySmall: GoogleFonts.plusJakartaSans(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      height: 1.38,
    ),
    labelLarge: GoogleFonts.plusJakartaSans(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    labelMedium: GoogleFonts.plusJakartaSans(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
    ),
    labelSmall: GoogleFonts.plusJakartaSans(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.textSecondary,
      letterSpacing: 0.1,
    ),
  );

  final pillShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(50));

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: _kHeadingLetterTight,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        side: billieCardGlassBorderSide,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cardElevated,
      labelStyle: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary, fontWeight: FontWeight.w500, fontSize: 14),
      hintStyle: GoogleFonts.plusJakartaSans(
        color: AppColors.textSecondary.withValues(alpha: 0.8),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimens.radiusMd)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        borderSide: const BorderSide(color: BillieCompat.outlineMuted),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textPrimary,
      elevation: 6,
      highlightElevation: 10,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: pillShape,
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        side: const BorderSide(color: BillieCompat.outlineMuted),
        shape: pillShape,
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryLight,
        shape: pillShape,
        textStyle: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.cardElevated,
      selectedColor: AppColors.primary.withValues(alpha: 0.35),
      labelStyle: GoogleFonts.plusJakartaSans(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 13),
      secondarySelectedColor: AppColors.primaryLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
    ),
  );
}
