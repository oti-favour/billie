import 'dart:math' as math;

import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/navigation/billr_shell_nav.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/billr_theme.dart';
import 'package:billtracker/utils/money_format.dart';
import 'package:billtracker/widgets/bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Insights — Billr export layout: month pill, CASH FLOW multi-month bars, CATEGORY BREAKDOWN donut.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  bool _inMonth(DateTime d, DateTime m) => d.year == m.year && d.month == m.month;

  /// Six months ending at [_focusedMonth] (inclusive), oldest first.
  List<DateTime> _sixMonthsWindow() {
    return List.generate(6, (i) => DateTime(_focusedMonth.year, _focusedMonth.month - 5 + i));
  }

  double _unpaidTotalInMonth(List<Bill> bills, DateTime month) {
    return bills
        .where((b) => _inMonth(b.nextDueDate, month) && !b.isPaid)
        .fold<double>(0, (a, b) => a + b.amount);
  }

  bool _isCalendarCurrentMonth(DateTime m) {
    final n = DateTime.now();
    return m.year == n.year && m.month == n.month;
  }

  static const _donutPalette = [
    AppColors.primary,
    AppColors.primaryLight,
    AppColors.success,
    AppColors.warning,
    AppColors.danger,
  ];

  /// Category name, whole percent (sums to 100), color.
  List<(String, int, Color)> _categoryLegend(List<Bill> bills, DateTime month, CategoriesNotifier catNotifier) {
    final unpaid = bills.where((b) => _inMonth(b.nextDueDate, month) && !b.isPaid).toList();
    final byCat = <String, double>{};
    for (final b in unpaid) {
      byCat[b.categoryId] = (byCat[b.categoryId] ?? 0) + b.amount;
    }
    final total = byCat.values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) {
      return [('Add bills', 100, AppColors.textMuted)];
    }
    final entries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final exact = entries.map((e) => (e.value / total) * 100.0).toList();
    final ints = exact.map((p) => p.floor()).toList();
    var sum = ints.fold<int>(0, (a, b) => a + b);
    while (sum < 100) {
      var bestI = 0;
      var bestFrac = -1.0;
      for (var i = 0; i < exact.length; i++) {
        final frac = exact[i] - ints[i];
        if (frac > bestFrac) {
          bestFrac = frac;
          bestI = i;
        }
      }
      ints[bestI]++;
      sum++;
    }
    while (sum > 100) {
      var bestI = 0;
      var bestRem = -1;
      for (var i = 0; i < ints.length; i++) {
        if (ints[i] > bestRem) {
          bestRem = ints[i];
          bestI = i;
        }
      }
      if (ints[bestI] <= 0) break;
      ints[bestI]--;
      sum--;
    }
    return List.generate(entries.length, (i) {
      final name = catNotifier.byId(entries[i].key)?.name ?? 'Other';
      return (name, ints[i], _donutPalette[i % _donutPalette.length]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final user = ref.watch(userProfileProvider);
    final catNotifier = ref.read(categoriesProvider.notifier);
    final incomeMonthly = user == null ? 0.0 : monthlyIncomeEquivalent(user.incomeAmount, user.incomeFrequency);
    final currency = user?.currencyCode ?? 'USD';

    final months = _sixMonthsWindow();
    final monthMetrics = <(double inc, double exp, double left, double barScale)>[];
    for (final m in months) {
      final exp = _unpaidTotalInMonth(bills, m);
      final inc = incomeMonthly;
      final left = inc - exp;
      final barScale = math.max(inc, math.max(exp, math.max(left.abs(), 1e-6)));
      monthMetrics.add((inc, exp, left, barScale));
    }

    const barMaxH = 110.0;
    double barH(double v, double scale) => (barMaxH * (v / scale)).clamp(5.0, barMaxH);

    final focusedExp = _unpaidTotalInMonth(bills, _focusedMonth);
    final leftFocused = incomeMonthly - focusedExp;

    final legend = _categoryLegend(bills, _focusedMonth, catNotifier);
    final donutTotal = focusedExp;

    final monthTitle = DateFormat.yMMMM().format(_focusedMonth);
    final topPad = MediaQuery.paddingOf(context).top + 16;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.background,
              child: ListView(
                padding: EdgeInsets.fromLTRB(0, topPad, 0, 120),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Insights', style: AppText.h1.copyWith(fontSize: 26)),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _MonthNavDot(
                                icon: LucideIcons.chevronLeft,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                                  });
                                },
                              ),
                              Column(
                                children: [
                                  Text(
                                    monthTitle,
                                    style: AppText.body.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                  if (_isCalendarCurrentMonth(_focusedMonth))
                                    Text(
                                      'Current month',
                                      style: AppText.caption.copyWith(fontSize: 10),
                                    ),
                                ],
                              ),
                              _MonthNavDot(
                                icon: LucideIcons.chevronRight,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CASH FLOW',
                                    style: AppText.kicker.copyWith(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    alignment: Alignment.centerLeft,
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      formatMoneyAdaptive(currency, leftFocused),
                                      style: AppText.h1.copyWith(fontSize: 28),
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _CashLegendDot(AppColors.primaryLight, 'Income'),
                                  const SizedBox(height: 6),
                                  _CashLegendDot(AppColors.danger, 'Expense'),
                                  const SizedBox(height: 6),
                                  _CashLegendDot(AppColors.success, 'Left'),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 132,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(6, (i) {
                                final m = months[i];
                                final active = m.year == _focusedMonth.year && m.month == _focusedMonth.month;
                                final met = monthMetrics[i];
                                final leftVal = met.$3;
                                final scale = met.$4;
                                final leftColor = leftVal >= 0 ? AppColors.success : AppColors.danger;
                                return Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      SizedBox(
                                        height: barMaxH,
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            _CashMicroBar(
                                              h: barH(met.$1, scale),
                                              color: AppColors.primaryLight,
                                              emphasize: active,
                                            ),
                                            const SizedBox(width: 5),
                                            _CashMicroBar(
                                              h: barH(met.$2, scale),
                                              color: AppColors.danger,
                                              emphasize: active,
                                            ),
                                            const SizedBox(width: 5),
                                            _CashMicroBar(
                                              h: barH(leftVal.abs(), scale),
                                              color: leftColor,
                                              emphasize: active,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        DateFormat('MMM').format(m),
                                        style: AppText.caption.copyWith(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: active ? AppColors.primaryLight : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CATEGORY BREAKDOWN',
                            style: AppText.kicker.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 150,
                                height: 150,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CustomPaint(
                                      size: const Size(150, 150),
                                      painter: _InsightsDonutPainter(legend),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('Total', style: AppText.caption.copyWith(fontSize: 10)),
                                        Text(
                                          formatMoneyAdaptive(currency, donutTotal),
                                          style: AppText.title.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  children: legend
                                      .map(
                                        (c) => Padding(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 10,
                                                height: 10,
                                                decoration: BoxDecoration(shape: BoxShape.circle, color: c.$3),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  c.$1,
                                                  style: AppText.body.copyWith(fontSize: 12),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Text(
                                                '${c.$2}%',
                                                style: AppText.body.copyWith(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: BottomNav(
              active: 'insights',
              onTabSelected: (id) {
                ref.read(shellTabIndexProvider.notifier).state = billrBottomNavToShellIndex(id);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthNavDot extends StatelessWidget {
  const _MonthNavDot({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 16,
            color: onTap == null ? AppColors.textMuted : AppColors.primaryLight,
          ),
        ),
      ),
    );
  }
}

class _CashLegendDot extends StatelessWidget {
  const _CashLegendDot(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppText.caption.copyWith(fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _CashMicroBar extends StatelessWidget {
  const _CashMicroBar({
    required this.h,
    required this.color,
    required this.emphasize,
  });

  final double h;
  final Color color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 11,
      height: h,
      decoration: BoxDecoration(
        color: emphasize ? color : color.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }
}

class _InsightsDonutPainter extends CustomPainter {
  _InsightsDonutPainter(this.cats);

  final List<(String, int, Color)> cats;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 54.0;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..color = AppColors.background;
    canvas.drawCircle(center, radius, bg);

    double start = -math.pi / 2;
    for (final c in cats) {
      final sweep = (c.$2 / 100) * 2 * math.pi;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..color = c.$3;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _InsightsDonutPainter oldDelegate) {
    return oldDelegate.cats != cats;
  }
}
