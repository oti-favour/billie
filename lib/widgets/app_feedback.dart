import 'package:another_flushbar/flushbar.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Top-positioned toasts with rounded corners + palette alignment (Flushbar = easy Undo).
class AppFeedback {
  AppFeedback._();

  static Flushbar<void> _base({
    required String message,
    required Color accent,
    required Widget icon,
    Duration duration = const Duration(seconds: 3),
    Widget? mainButton,
  }) {
    return Flushbar<void>(
      message: message,
      duration: duration,
      flushbarPosition: FlushbarPosition.TOP,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: BorderRadius.circular(16),
      backgroundColor: AppColors.card,
      leftBarIndicatorColor: accent,
      icon: icon,
      messageColor: AppColors.textPrimary,
      mainButton: mainButton,
      boxShadows: AppShadows.cardPurple,
    );
  }

  static Future<void> billMarkedPaid(BuildContext context) {
    return _base(
      message: '✓ Bill marked as paid',
      accent: AppColors.success,
      icon: PhosphorIcon(PhosphorIconsFill.checkCircle, color: AppColors.success, size: 22),
    ).show(context);
  }

  static Future<void> billMarkedUnpaid(BuildContext context) {
    return _base(
      message: 'Bill marked unpaid',
      accent: AppColors.primaryLight,
      icon: PhosphorIcon(PhosphorIconsRegular.circleDashed, color: AppColors.primaryLight, size: 22),
    ).show(context);
  }

  static Future<void> billAdded(BuildContext context) {
    return _base(
      message: 'Bill added successfully',
      accent: AppColors.primary,
      icon: PhosphorIcon(PhosphorIconsFill.plusCircle, color: AppColors.primary, size: 22),
    ).show(context);
  }

  static Future<void> billUpdated(BuildContext context) {
    return _base(
      message: 'Bill updated',
      accent: AppColors.primaryLight,
      icon: PhosphorIcon(PhosphorIconsRegular.pencilSimple, color: AppColors.primaryLight, size: 22),
    ).show(context);
  }

  static Future<void> billDeleted(
    BuildContext context, {
    required VoidCallback onUndo,
  }) {
    late final Flushbar<void> bar;
    bar = Flushbar<void>(
      message: 'Bill deleted',
      duration: const Duration(seconds: 4),
      flushbarPosition: FlushbarPosition.TOP,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: BorderRadius.circular(16),
      backgroundColor: AppColors.card,
      leftBarIndicatorColor: AppColors.danger,
      icon: PhosphorIcon(PhosphorIconsRegular.trash, color: AppColors.danger, size: 22),
      messageColor: AppColors.textPrimary,
      boxShadows: AppShadows.cardPurple,
      mainButton: TextButton(
        onPressed: () {
          onUndo();
          bar.dismiss();
        },
        child: Text('Undo', style: AppText.body.copyWith(color: AppColors.primaryLight, fontWeight: FontWeight.w700)),
      ),
    );
    return bar.show(context);
  }

  /// Destructive reset confirmation — still top-aligned like other Billie toasts (not bottom SnackBar).
  static Future<void> allDataCleared(BuildContext context) {
    return _base(
      message: 'All local data cleared',
      accent: AppColors.primaryLight,
      icon: PhosphorIcon(PhosphorIconsFill.broom, color: AppColors.primaryLight, size: 22),
      duration: const Duration(seconds: 3),
    ).show(context);
  }

  static Future<void> reminderSet(BuildContext context, int? daysBefore) {
    final msg = daysBefore == null
        ? 'Reminders turned off for this bill'
        : 'Reminder set for $daysBefore day${daysBefore == 1 ? '' : 's'} before due date';
    return _base(
      message: msg,
      accent: AppColors.primary,
      icon: PhosphorIcon(PhosphorIconsFill.bell, color: AppColors.primary, size: 22),
    ).show(context);
  }
}
