import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/dashboard_charts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Deeper monthly analytics: totals, category split, and paid vs pending.
///
/// **Month rule:** matches [DashboardScreen] — bills whose [Bill.nextDueDate] falls in the focused month.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  bool _inMonth(DateTime d, DateTime m) => d.year == m.year && d.month == m.month;

  Color _leftHealthColor(double left, double income) {
    if (left < 0) return AppColors.danger;
    if (income > 0 && left < income * 0.1) return AppColors.warning;
    return AppColors.success;
  }

  Color _categoryColor(int index) {
    const palette = [
      Color(0xFFF1948A),
      Color(0xFFBB8FCE),
      Color(0xFFF5B041),
      Color(0xFFE74C3C),
      Color(0xFFAF7AC5),
      Color(0xFF85C1E2),
      Color(0xFFFF9F7B),
      Color(0xFFBDC3C7),
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final user = ref.watch(userProfileProvider);
    final catNotifier = ref.read(categoriesProvider.notifier);
    final inMonth = bills.where((b) => _inMonth(b.nextDueDate, _focusedMonth)).toList();
    final paidSum = inMonth.where((b) => b.isPaid).fold<double>(0, (a, b) => a + b.amount);
    final unpaidSum = inMonth.where((b) => !b.isPaid).fold<double>(0, (a, b) => a + b.amount);
    final incomeMonthly = user == null ? 0.0 : monthlyIncomeEquivalent(user.incomeAmount, user.incomeFrequency);
    final leftAfter = incomeMonthly - unpaidSum;

    final unpaidInMonth = inMonth.where((b) => !b.isPaid).toList();
    final byCat = <String, double>{};
    for (final b in unpaidInMonth) {
      byCat[b.categoryId] = (byCat[b.categoryId] ?? 0) + b.amount;
    }
    final segments = <DonutSegment>[];
    var i = 0;
    byCat.forEach((id, amt) {
      segments.add(DonutSegment(value: amt, color: _categoryColor(i++)));
    });
    segments.sort((a, b) => b.value.compareTo(a.value));
    final topEntry = byCat.entries.isEmpty ? null : byCat.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final topLabel = topEntry == null ? 'Add bills' : (catNotifier.byId(topEntry.key)?.name ?? 'Other');

    final monthTitle = DateFormat.yMMMM().format(_focusedMonth);
    final currency = user?.currencyCode ?? 'USD';
    final money = NumberFormat.simpleCurrency(name: currency);
    final t = Theme.of(context).textTheme;

    final leftAccent = _leftHealthColor(leftAfter, incomeMonthly);

    return ColoredBox(
      color: AppColors.background,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('Insights'),
            flexibleSpace: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.headerGradientStart, AppColors.headerGradientDeep],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SliverPadding(
            // Match dashboard rhythm: ~20px screen gutters + extra vertical air between analytics blocks.
            padding: const EdgeInsets.fromLTRB(AppDimens.paddingScreen, 20, AppDimens.paddingScreen, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                ReferenceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1)),
                        icon: PhosphorIcon(PhosphorIconsRegular.caretLeft, color: AppColors.textPrimary, size: 26),
                      ),
                      Expanded(
                        child: Text(monthTitle, textAlign: TextAlign.center, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1)),
                        icon: PhosphorIcon(PhosphorIconsRegular.caretRight, color: AppColors.textPrimary, size: 26),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 320.ms)
                    .slideY(begin: 0.04, curve: Curves.easeOutCubic),
                const SizedBox(height: 22),
                SpendingBarChart(
                  income: incomeMonthly,
                  expenses: unpaidSum,
                  leftAmount: leftAfter,
                  currencyCode: currency,
                )
                    .animate()
                    .fadeIn(duration: 360.ms, delay: 80.ms)
                    .slideY(begin: 0.05, curve: Curves.easeOutCubic),
                const SizedBox(height: 20),
                Text(
                  'Left after unpaid bills this month',
                  style: t.labelLarge?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  money.format(leftAfter),
                  style: billieHeroNumberStyle(fontSize: 32, color: leftAccent, weight: FontWeight.w800),
                ),
                const SizedBox(height: 24),
                DonutExpenseChart(
                  segments: segments,
                  centerAmount: topEntry?.value ?? 0,
                  centerLabel: topLabel,
                  currencyCode: currency,
                ),
                const SizedBox(height: 22),
                Text('Paid vs pending (this month)', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ReferenceCard(
                  child: Row(
                    children: [
                      Expanded(child: Text('Paid', style: t.bodyLarge)),
                      Text(money.format(paidSum), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ReferenceCard(
                  child: Row(
                    children: [
                      Expanded(child: Text('Still pending', style: t.bodyLarge)),
                      Text(money.format(unpaidSum), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
