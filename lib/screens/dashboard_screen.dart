import 'dart:async';

import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/navigation/billie_routes.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/screens/bill_form_screen.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/theme/bill_card_tokens.dart';
import 'package:billtracker/utils/bill_urgency.dart';
import 'package:billtracker/utils/category_phosphor_icons.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shimmer/shimmer.dart';

/// Primary “at a glance” home: greeting, monthly health, upcoming bills.
///
/// **Month rule:** bills whose [Bill.nextDueDate] falls in the focused month count toward totals.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  /// Brief shimmer on first mount so the screen feels “alive” even when Hive resolves instantly.
  bool _showShimmer = true;
  /// Cancellable timer: avoids pending timers in widget tests when the tree is torn down early.
  Timer? _shimmerEndTimer;

  @override
  void initState() {
    super.initState();
    _shimmerEndTimer = Timer(const Duration(milliseconds: 420), () {
      if (mounted) setState(() => _showShimmer = false);
    });
  }

  @override
  void dispose() {
    _shimmerEndTimer?.cancel();
    super.dispose();
  }

  bool _inMonth(DateTime d, DateTime m) => d.year == m.year && d.month == m.month;

  List<Bill> _billsInMonth(List<Bill> all) => all.where((b) => _inMonth(b.nextDueDate, _focusedMonth)).toList();

  Color _healthColor(double left, double income) {
    if (left < 0) return AppColors.danger;
    if (income > 0 && left < income * 0.1) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final user = ref.watch(userProfileProvider);
    ref.watch(categoriesProvider);
    final catNotifier = ref.read(categoriesProvider.notifier);
    final inMonth = _billsInMonth(bills);
    final unpaidMonth = inMonth.where((b) => !b.isPaid).toList();
    final billsDueTotal = unpaidMonth.fold<double>(0, (a, b) => a + b.amount);
    final incomeMonthly = user == null ? 0.0 : monthlyIncomeEquivalent(user.incomeAmount, user.incomeFrequency);
    final left = incomeMonthly - billsDueTotal;
    final health = _healthColor(left, incomeMonthly);
    final name = user?.firstName.trim().isNotEmpty == true ? user!.firstName : 'there';
    final monthTitle = DateFormat.yMMMM().format(_focusedMonth);
    final currency = user?.currencyCode ?? 'USD';
    final money = NumberFormat.simpleCurrency(name: currency);

    final upcoming = bills.where((b) => !b.isPaid).toList()
      ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

    final t = Theme.of(context).textTheme;

    return ColoredBox(
      color: AppColors.background,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              greeting: "Hey $name, here's your $monthTitle",
              onSettings: () => ref.read(shellTabIndexProvider.notifier).state = 3,
              onPrevMonth: () => setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1)),
              onNextMonth: () => setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1)),
            ),
          ),
          // Extra horizontal padding + bottom inset so content clears FAB and feels less cramped.
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            sliver: SliverToBoxAdapter(
              child: _showShimmer
                  ? _DashboardShimmer()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly snapshot',
                          style: t.labelLarge?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                        ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.04, curve: Curves.easeOutCubic),
                        const SizedBox(height: 16),
                        _SummaryCard(
                              income: incomeMonthly,
                              billsTotal: billsDueTotal,
                              left: left,
                              accent: health,
                              format: money,
                            )
                            .animate()
                            .fadeIn(duration: 360.ms, delay: 80.ms)
                            .slideY(begin: 0.06, curve: Curves.easeOutCubic),
                        const SizedBox(height: 36),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Upcoming bills', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            TextButton(
                              onPressed: () => ref.read(shellTabIndexProvider.notifier).state = 1,
                              child: const Text('See all'),
                            ),
                          ],
                        ).animate().fadeIn(duration: 320.ms, delay: 120.ms),
                        const SizedBox(height: 14),
                        if (upcoming.isEmpty)
                          const _DashboardEmptyState()
                              .animate()
                              .fadeIn(duration: 400.ms, delay: 160.ms)
                              .slideY(begin: 0.05, curve: Curves.easeOutCubic)
                        else
                          ...upcoming.take(8).toList().asMap().entries.map(
                                (e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _UpcomingTile(
                                    bill: e.value,
                                    index: e.key,
                                    categoryIcon: categoryPhosphorIcon(
                                      catNotifier.byId(e.value.categoryId)?.iconKey ?? 'category',
                                    ),
                                    categoryName: catNotifier.byId(e.value.categoryId)?.name ?? 'Other',
                                    money: money,
                                    onTap: () => Navigator.of(context).push<void>(
                                          billieFadeSlideRoute(BillFormScreen(existing: e.value)),
                                        ),
                                    onPaid: () async {
                                      await ref.read(billsProvider.notifier).markPaid(e.value.id);
                                      if (context.mounted) await AppFeedback.billMarkedPaid(context);
                                    },
                                  ),
                                ),
                              ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton placeholders: communicates “loading” without implying an error state.
class _DashboardShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceVariant,
      highlightColor: AppColors.card.withValues(alpha: 0.9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 14, width: 140, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
          const SizedBox(height: 20),
          Container(
            height: 160,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppDimens.radiusMd)),
          ),
          const SizedBox(height: 28),
          Container(height: 14, width: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
          const SizedBox(height: 14),
          ...List.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                height: 72,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppDimens.radiusMd)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardEmptyState extends StatelessWidget {
  const _DashboardEmptyState();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(color: AppColors.outlineMuted),
        boxShadow: AppShadows.cardPurple,
      ),
      child: Column(
        children: [
          PhosphorIcon(PhosphorIconsDuotone.receipt, color: AppColors.secondary, size: 72, duotoneSecondaryColor: AppColors.primary),
          const SizedBox(height: 20),
          Text('No bills yet', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(
            'Tap + to add your first bill',
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.greeting,
    required this.onSettings,
    required this.onPrevMonth,
    required this.onNextMonth,
  });

  final String greeting;
  final VoidCallback onSettings;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    // Gradient: deep purple into the page background so the hero doesn’t feel like a hard cut.
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.headerGradientStart, AppColors.headerGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppDimens.radiusLg)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onSettings,
                    icon: PhosphorIcon(PhosphorIconsRegular.gearSix, color: AppColors.textPrimary, size: 26),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onPrevMonth,
                    icon: PhosphorIcon(PhosphorIconsRegular.caretLeft, color: AppColors.textPrimary, size: 26),
                  ),
                  IconButton(
                    onPressed: onNextMonth,
                    icon: PhosphorIcon(PhosphorIconsRegular.caretRight, color: AppColors.textPrimary, size: 26),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  greeting,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Summary numbers count up on first paint — makes totals feel “computed live” rather than static text.
class _SummaryCard extends StatefulWidget {
  const _SummaryCard({
    required this.income,
    required this.billsTotal,
    required this.left,
    required this.accent,
    required this.format,
  });

  final double income;
  final double billsTotal;
  final double left;
  final Color accent;
  final NumberFormat format;

  @override
  State<_SummaryCard> createState() => _SummaryCardState();
}

class _SummaryCardState extends State<_SummaryCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final p = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic).value;
        final inc = widget.income * p;
        final bills = widget.billsTotal * p;
        final left = widget.left * p;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(color: AppColors.outlineMuted),
            boxShadow: AppShadows.cardPurple,
          ),
          padding: const EdgeInsets.all(AppDimens.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Income (monthly view)',
                      style: t.labelMedium?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    widget.format.format(inc),
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Bills due this month',
                      style: t.labelMedium?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ),
                  Text(
                    widget.format.format(bills),
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const Divider(height: 36, color: AppColors.outlineMuted),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      'Left after bills',
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    ),
                  ),
                  Text(
                    widget.format.format(left),
                    style: billieHeroNumberStyle(fontSize: 30, color: widget.accent, weight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bill row: left urgency strip + tinted category glyph + bold amount + elastic check interaction.
class _UpcomingTile extends ConsumerStatefulWidget {
  const _UpcomingTile({
    required this.bill,
    required this.index,
    required this.categoryIcon,
    required this.categoryName,
    required this.money,
    required this.onTap,
    required this.onPaid,
  });

  final Bill bill;
  final int index;
  final IconData categoryIcon;
  final String categoryName;
  final NumberFormat money;
  final VoidCallback onTap;
  final Future<void> Function() onPaid;

  @override
  ConsumerState<_UpcomingTile> createState() => _UpcomingTileState();
}

class _UpcomingTileState extends ConsumerState<_UpcomingTile> with SingleTickerProviderStateMixin {
  late final AnimationController _checkPop;

  @override
  void initState() {
    super.initState();
    _checkPop = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  }

  @override
  void dispose() {
    _checkPop.dispose();
    super.dispose();
  }

  Future<void> _handlePaid() async {
    await HapticFeedback.lightImpact();
    await _checkPop.forward(from: 0);
    await widget.onPaid();
  }

  @override
  Widget build(BuildContext context) {
    final days = daysUntilDue(widget.bill.nextDueDate);
    final duePhrase = widget.bill.isPaid
        ? 'Paid'
        : days == 0
            ? 'Due today'
            : days > 0
                ? 'Due in $days days'
                : '${-days} days overdue';

    final accent = billUrgencyAccentColor(widget.bill);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            border: Border.all(color: AppColors.outlineMuted),
            boxShadow: AppShadows.cardPurple,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            // Stack + positioned strip: [Row]+[CrossAxisAlignment.stretch] under a [Column] gets
            // infinite max height and fails layout; [IntrinsicHeight]+[Expanded] under-measures height.
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: billCategoryIconDecoration(accent),
                        child: PhosphorIcon(
                          widget.categoryIcon,
                          color: billCategoryIconForeground(accent),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.bill.name,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.categoryName} • $duePhrase',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        widget.money.format(widget.bill.amount),
                        textAlign: TextAlign.right,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                      ),
                      if (!widget.bill.isPaid) ...[
                        const SizedBox(width: 4),
                        ScaleTransition(
                          // easeOutBack gives a satisfying “bounce” without overshooting past 1.0 like elastic curves can.
                          scale: Tween<double>(begin: 1, end: 1.28).animate(
                            CurvedAnimation(parent: _checkPop, curve: Curves.easeOutBack),
                          ),
                          child: IconButton(
                            tooltip: 'Mark paid',
                            onPressed: _handlePaid,
                            icon: PhosphorIcon(
                              PhosphorIconsFill.checkCircle,
                              color: AppColors.success,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 4,
                  child: ColoredBox(color: accent),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 380.ms, delay: (160 + widget.index * 100).ms).slideY(begin: 0.07, curve: Curves.easeOutCubic);
  }
}
