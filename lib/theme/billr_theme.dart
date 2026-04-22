import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const background = Color(0xFF0D0D14);
  static const card = Color(0xFF1A1A2E);
  static const cardElevated = Color(0xFF2A2A40);
  static const primary = Color(0xFF7C3AED);
  static const primaryLight = Color(0xFFA78BFA);
  static const success = Color(0xFF10B981);
  static const warning = Color(0xFFF59E0B);
  static const danger = Color(0xFFEF4444);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF8A8AA3);
  static const textMuted = Color(0xFF5B5B73);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary],
  );

  static const purpleDeepGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
  );

  static const successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );
}

class AppText {
  static TextStyle _base(double size, FontWeight w, {Color? color, double? letter, double? height}) =>
      GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: w, color: color ?? AppColors.textPrimary, letterSpacing: letter, height: height);

  static TextStyle hero = _base(54, FontWeight.w800, letter: -2, height: 1);
  static TextStyle h1 = _base(28, FontWeight.w800, letter: -0.5);
  static TextStyle h2 = _base(22, FontWeight.w800, letter: -0.5);
  static TextStyle title = _base(16, FontWeight.w700);
  static TextStyle body = _base(14, FontWeight.w600);
  static TextStyle label = _base(12, FontWeight.w500, color: AppColors.textSecondary);
  static TextStyle caption = _base(11, FontWeight.w500, color: AppColors.textSecondary);
  static TextStyle kicker = _base(11, FontWeight.w700, color: AppColors.primaryLight, letter: 1.5);
  static TextStyle chip = _base(9, FontWeight.w700, letter: 0.3);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.primaryLight,
      surface: AppColors.card,
      error: AppColors.danger,
    ),
    textTheme: GoogleFonts.plusJakartaSansTextTheme(ThemeData.dark().textTheme),
  );
}
