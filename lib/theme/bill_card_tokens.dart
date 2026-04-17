import 'package:billtracker/models/bill.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/utils/bill_urgency.dart';
import 'package:flutter/material.dart';

/// Maps bill urgency to the same accent used for the left strip and category chip tint.
/// Keeps dashboard + bill list visually aligned without duplicating switch logic.
Color billUrgencyAccentColor(Bill bill) {
  switch (billUrgency(bill)) {
    case BillUrgency.paid:
      return AppColors.success;
    case BillUrgency.dueSoon:
      return AppColors.warning;
    case BillUrgency.overdue:
      return AppColors.danger;
    case BillUrgency.ok:
      return AppColors.primary;
  }
}

/// Soft wash behind the category glyph — matches the strip hue so the row reads as one unit.
BoxDecoration billCategoryIconDecoration(Color urgencyAccent) {
  return BoxDecoration(
    color: urgencyAccent.withValues(alpha: 0.16),
    borderRadius: BorderRadius.circular(14),
  );
}

/// Icon color: lightened accent so Phosphor strokes stay legible on the tinted well.
Color billCategoryIconForeground(Color urgencyAccent) {
  return Color.lerp(urgencyAccent, AppColors.textPrimary, 0.5)!;
}
