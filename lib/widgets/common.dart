import 'package:billtracker/theme/billr_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class PillButton extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback? onTap;
  const PillButton({super.key, required this.label, this.primary = true, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: primary ? AppColors.primaryGradient : null,
          color: primary ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
          border: primary ? null : Border.all(color: AppColors.primaryLight.withValues(alpha:0.3)),
          boxShadow: primary
              ? [BoxShadow(color: AppColors.primary.withValues(alpha:0.4), blurRadius: 30, offset: const Offset(0, 12))]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(label, style: AppText.body.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class CategoryIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  const CategoryIcon({super.key, required this.icon, required this.color, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, size: size * 0.42, color: color),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const StatusChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.14),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(label, style: AppText.chip.copyWith(color: color)),
    );
  }
}

/// Solid PAID / UNPAID / OVERDUE pill for the Bills screen (Billr-style).
class BillStatusPill extends StatelessWidget {
  final String label;
  const BillStatusPill({super.key, required this.label});

  Color get _background {
    return switch (label) {
      'PAID' => AppColors.success,
      'OVERDUE' => AppColors.danger,
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppText.chip.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class BillRow extends StatelessWidget {
  final String name;
  final String due;
  final double amount;
  /// When set (e.g. from `NumberFormat`), overrides the default `$` + fixed decimals.
  final String? formattedAmount;
  final IconData icon;
  final Color color;
  final String? statusLabel;
  final Color? statusColor;
  const BillRow({
    super.key,
    required this.name,
    required this.due,
    required this.amount,
    this.formattedAmount,
    required this.icon,
    required this.color,
    this.statusLabel,
    this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          CategoryIcon(icon: icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.body),
                const SizedBox(height: 2),
                Text(due, style: AppText.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formattedAmount ?? '\$${amount.toStringAsFixed(2)}', style: AppText.title.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
              if (statusLabel != null) ...[
                const SizedBox(height: 4),
                StatusChip(label: statusLabel!, color: statusColor ?? AppColors.primaryLight),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? trailing;
  /// When set, makes the trailing label tappable (e.g. “See all” → Bills tab).
  final VoidCallback? onTrailingTap;
  const SectionHeader({super.key, required this.title, this.trailing, this.onTrailingTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
          if (trailing != null)
            onTrailingTap != null
                ? GestureDetector(
                    onTap: onTrailingTap,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      trailing!,
                      style: AppText.label.copyWith(color: AppColors.primaryLight, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  )
                : Text(trailing!, style: AppText.label.copyWith(color: AppColors.primaryLight, fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}

class SummaryCardPurple extends StatelessWidget {
  final String label;
  final String currencySymbol;
  final String amount;
  final String cents;
  final String trailing;
  const SummaryCardPurple({
    super.key,
    required this.label,
    required this.currencySymbol,
    required this.amount,
    required this.cents,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.purpleDeepGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -24, top: -24,
            child: Container(width: 96, height: 96,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primaryLight.withValues(alpha:0.25))),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption.copyWith(color: Colors.white.withValues(alpha:0.75), fontSize: 12)),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(currencySymbol, style: AppText.body.copyWith(fontSize: 14)),
                    Text(amount, style: AppText.h1.copyWith(fontSize: 28)),
                    if (cents.isNotEmpty)
                      Text(cents, style: AppText.body.copyWith(fontSize: 16, color: Colors.white.withValues(alpha:0.75))),
                  ]),
                  Text(trailing, style: AppText.chip.copyWith(fontSize: 11, color: Colors.white.withValues(alpha:0.85))),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SummaryCardGreen extends StatelessWidget {
  final String currencySymbol;
  final String amount;
  final String cents;
  const SummaryCardGreen({super.key, required this.currencySymbol, required this.amount, required this.cents});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withValues(alpha:0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.success)),
            const SizedBox(width: 8),
            Text('Safe to spend', style: AppText.caption.copyWith(fontSize: 12)),
          ]),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(currencySymbol, style: AppText.body.copyWith(fontSize: 14, color: AppColors.success)),
                Text(amount, style: AppText.h1.copyWith(fontSize: 28, color: AppColors.success)),
                if (cents.isNotEmpty)
                  Text(cents, style: AppText.body.copyWith(fontSize: 16, color: AppColors.success.withValues(alpha:0.7))),
              ]),
              Text('after all bills', style: AppText.caption.copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class ChevronRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Color color;
  final bool toggle;
  final bool on;
  /// Non-toggle rows: whole row tap (e.g. navigate / open editor).
  final VoidCallback? onTap;
  /// Toggle rows: flip switch (Billr Settings).
  final ValueChanged<bool>? onToggleChanged;

  const ChevronRow({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.color = AppColors.primaryLight,
    this.toggle = false,
    this.on = false,
    this.onTap,
    this.onToggleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.body.copyWith(fontSize: 13)),
                if (value != null) ...[
                  const SizedBox(height: 2),
                  Text(value!, style: AppText.caption.copyWith(fontSize: 11)),
                ],
              ],
            ),
          ),
          if (toggle)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggleChanged == null ? null : () => onToggleChanged!(!on),
              child: Container(
                width: 40,
                height: 24,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: on ? AppColors.primary : AppColors.cardElevated,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Align(
                  alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                  ),
                ),
              ),
            )
          else
            const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textMuted),
        ],
      ),
    );

    if (toggle) {
      return Material(color: Colors.transparent, child: row);
    }
    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, child: row),
      );
    }
    return Material(color: Colors.transparent, child: row);
  }
}

bool _billRowTooltipsForPointerUi(BuildContext context) {
  if (kIsWeb) return true;
  switch (Theme.of(context).platform) {
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
    case TargetPlatform.fuchsia:
      return true;
    default:
      return false;
  }
}

/// Desktop / web: hover tooltip. Mobile: TalkBack / VoiceOver reads [Semantics.onLongPressHint].
Widget wrapBillRowInteractionHints({
  required BuildContext context,
  required bool isPaid,
  required Widget child,
}) {
  final useTooltip = _billRowTooltipsForPointerUi(context);
  final msg = isPaid ? 'Tap to edit · Long press to mark unpaid' : 'Tap to edit · Long press to mark paid';
  if (useTooltip) {
    return Tooltip(
      message: msg,
      waitDuration: const Duration(milliseconds: 350),
      child: child,
    );
  }
  return Semantics(
    button: true,
    onLongPressHint: isPaid ? 'Mark bill as unpaid' : 'Mark bill as paid',
    child: child,
  );
}
