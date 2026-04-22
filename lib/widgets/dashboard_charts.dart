import 'dart:math' as math;

import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Premium card shell: 20px insets + radius, glassy 5% white rim, purple lift shadow (depth without new colors).
class ReferenceCard extends StatelessWidget {
  const ReferenceCard({super.key, required this.child, this.padding = const EdgeInsets.all(AppDimens.cardPadding)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        // Same 1px / 5% white rim as Material cards — reads as a crisp glass edge on dark fills.
        border: Border.all(
          width: billieCardGlassBorderSide.width,
          color: billieCardGlassBorderSide.color,
        ),
        boxShadow: AppShadows.cardPurple,
      ),
      child: child,
    );
  }
}

/// Horizontal dashed grid behind the three bars.
class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.lineCount});

  final int lineCount;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.25)
      ..strokeWidth = 1;

    for (var i = 0; i <= lineCount; i++) {
      final y = size.height * i / lineCount;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    final total = (end - start).distance;
    final dir = (end - start) / total;
    var dist = 0.0;
    while (dist < total) {
      final a = start + dir * dist;
      final b = start + dir * math.min(dist + dashWidth, total);
      canvas.drawLine(a, b, paint);
      dist += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Three rounded-top bars for income / expenses / left (Insights).
class SpendingBarChart extends StatelessWidget {
  const SpendingBarChart({
    super.key,
    required this.income,
    required this.expenses,
    required this.leftAmount,
    required this.currencyCode,
  });

  final double income;
  final double expenses;
  final double leftAmount;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    const maxBarH = 140.0;
    final maxV = math.max(math.max(income, expenses), math.max(0.0, leftAmount));
    final scale = maxV <= 0 ? 0.0 : maxBarH / maxV;

    double h(double v) => (math.max(0, v) * scale).clamp(8.0, maxBarH);

    final moneyFmt = NumberFormat.simpleCurrency(name: currencyCode, decimalDigits: 0);
    return ReferenceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: maxBarH + 52,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _DashedLinePainter(lineCount: 4),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _BarColumn(
                            height: h(income),
                            color: BillieCompat.chartIncome,
                            amount: income,
                            caption: 'INCOME',
                            moneyFmt: moneyFmt,
                          ),
                          _BarColumn(
                            height: h(expenses),
                            color: BillieCompat.chartExpense,
                            amount: expenses,
                            caption: 'EXPENSES',
                            moneyFmt: moneyFmt,
                          ),
                          _BarColumn(
                            height: h(leftAmount),
                            color: BillieCompat.chartLeft,
                            amount: leftAmount,
                            caption: 'LEFT',
                            moneyFmt: moneyFmt,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BarColumn extends StatelessWidget {
  const _BarColumn({
    required this.height,
    required this.color,
    required this.amount,
    required this.caption,
    required this.moneyFmt,
  });

  final double height;
  final Color color;
  final double amount;
  final String caption;
  final NumberFormat moneyFmt;

  @override
  Widget build(BuildContext context) {
    final money = moneyFmt.format(amount);
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            money,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 56,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
          ),
        ],
      ),
    );
  }
}

/// Donut breakdown by category.
class DonutExpenseChart extends StatelessWidget {
  const DonutExpenseChart({
    super.key,
    required this.segments,
    required this.centerAmount,
    required this.centerLabel,
    required this.currencyCode,
  });

  final List<DonutSegment> segments;
  final double centerAmount;
  final String centerLabel;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.simpleCurrency(name: currencyCode, decimalDigits: 0);

    return ReferenceCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'EXPENSES',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: const Size(220, 220),
                  painter: _DonutPainter(segments: segments.isEmpty ? DonutExpenseChart.placeholderSegments : segments),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      // Phosphor reads more “product” than Material’s default star glyph.
                      child: PhosphorIcon(PhosphorIconsFill.star, color: Colors.white, size: 26),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      fmt.format(centerAmount),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      centerLabel.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static final List<DonutSegment> placeholderSegments = [
    DonutSegment(value: 1, color: AppColors.cardElevated),
  ];
}

class DonutSegment {
  DonutSegment({required this.value, required this.color});

  final double value;
  final Color color;
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.segments});

  final List<DonutSegment> segments;

  static const _stroke = 28.0;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - _stroke / 2;
    final total = segments.fold<double>(0, (a, s) => a + s.value);
    if (total <= 0) return;

    final n = segments.length;
    const gapEach = 0.06;
    final totalGaps = gapEach * n;
    final avail = 2 * math.pi - totalGaps;
    var start = -math.pi / 2 + gapEach / 2;

    for (final seg in segments) {
      final sweep = (seg.value / total) * avail;
      final paint = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep + gapEach;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.segments != segments;
  }
}
