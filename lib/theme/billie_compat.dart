import 'package:flutter/material.dart';

import 'billr_theme.dart';

/// Layout / chart tokens still used by screens not yet ported to the Billr export.
/// Prefer [AppColors] from [billr_theme.dart] for product chrome.
abstract final class BillieCompat {
  static const headerGradientStart = Color(0xFF2D1B69);
  static const headerGradientEnd = Color(0xFF0D0D14);
  static const headerGradientDeep = headerGradientStart;
  static const outlineMuted = Color(0x337C3AED);
  static const chartExpense = Color(0xFFFB7185);

  static Color get chartIncome => AppColors.success;
  static Color get chartLeft => AppColors.primary;
}
