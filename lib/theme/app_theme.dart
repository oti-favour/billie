import 'package:billtracker/theme/billie_page_transitions.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Refined dark palette + typography tokens for a premium finance feel.
///
/// DM Sans reads clearly at small sizes; DM Serif Display is reserved for hero
/// currency figures so large numbers feel editorial, not spreadsheet-y.
class AppColors {
  static const background = Color(0xFF0D0D14);
  static const card = Color(0xFF1A1A2E);
  /// Slightly lifted controls vs flat cards (inputs, chips).
  static const surfaceVariant = Color(0xFF222338);
  static const primary = Color(0xFF7C3AED);
  static const secondary = Color(0xFFA78BFA);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const textPrimary = Color(0xFFF8FAFC);
  static const textSecondary = Color(0xFF94A3B8);

  /// Header fades from deep violet into the page background (requested gradient).
  static const headerGradientStart = Color(0xFF2D1B69);
  static const headerGradientEnd = Color(0xFF0D0D14);

  /// Bar chart accents (kept distinct from semantic “paid / due” colors).
  static const chartIncome = success;
  static const chartExpense = Color(0xFFFB7185);
  static const chartLeft = primary;

  /// Aliases for legacy call sites during the polish pass.
  static const surface = card;
  static const urgentGreen = success;
  static const urgentYellow = warning;
  static const urgentRed = danger;
  static const accentMint = success;
  static const income = chartIncome;
  static const expense = chartExpense;
  static const primaryDark = primary;
  static const headerGradientDeep = headerGradientStart;
  static const outlineMuted = Color(0x337C3AED);
}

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
  static const radiusMd = 18.0;
  static const paddingScreen = 22.0;
  static const cardPadding = 22.0;
}

/// DM Serif Display for hero amounts (dashboard “left after bills”).
TextStyle billieHeroNumberStyle({
  required double fontSize,
  required Color color,
  FontWeight weight = FontWeight.w800,
}) {
  return GoogleFonts.dmSerifDisplay(
    fontSize: fontSize,
    fontWeight: weight,
    color: color,
    height: 1.05,
  );
}

/// Material 3 theme: DM Sans everywhere via [TextTheme], custom page transitions.
ThemeData buildBillieTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      surface: AppColors.card,
      primary: AppColors.primary,
      onSurface: AppColors.textPrimary,
      secondary: AppColors.secondary,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: AppColors.background,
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

  // Weight hierarchy: subtitles lighter, body medium, headings bold, key numbers extrabold.
  final dmSans = GoogleFonts.dmSansTextTheme(base.textTheme);
  final textTheme = dmSans.copyWith(
    displayLarge: dmSans.displayLarge?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
    displayMedium: dmSans.displayMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
    displaySmall: dmSans.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
    headlineLarge: dmSans.headlineLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineMedium: dmSans.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineSmall: dmSans.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    titleLarge: dmSans.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    titleMedium: dmSans.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleSmall: dmSans.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    bodyLarge: dmSans.bodyLarge?.copyWith(fontWeight: FontWeight.w500, color: AppColors.textPrimary),
    // Subtitles / helper lines stay light (w300) so hierarchy reads: light → medium body → bold headings.
    bodyMedium: dmSans.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: AppColors.textSecondary),
    bodySmall: dmSans.bodySmall?.copyWith(fontWeight: FontWeight.w300, color: AppColors.textSecondary, height: 1.38),
    labelLarge: dmSans.labelLarge?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    labelMedium: dmSans.labelMedium?.copyWith(fontWeight: FontWeight.w300, color: AppColors.textSecondary),
    labelSmall: dmSans.labelSmall?.copyWith(fontWeight: FontWeight.w300, color: AppColors.textSecondary, letterSpacing: 0.2),
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: GoogleFonts.dmSans(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        side: const BorderSide(color: AppColors.outlineMuted),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceVariant,
      labelStyle: GoogleFonts.dmSans(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
      hintStyle: GoogleFonts.dmSans(color: AppColors.textSecondary.withValues(alpha: 0.8)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimens.radiusMd)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        borderSide: const BorderSide(color: AppColors.outlineMuted),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textPrimary,
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.surfaceVariant,
      selectedColor: AppColors.primary.withValues(alpha: 0.35),
      labelStyle: GoogleFonts.dmSans(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
      secondarySelectedColor: AppColors.secondary,
    ),
  );
}
