import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/navigation/billie_routes.dart';
import 'package:billtracker/navigation/billr_shell_nav.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/notifications_provider.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/screens/ask_billie_screen.dart';
import 'package:billtracker/screens/bill_form_screen.dart';
import 'package:billtracker/screens/notifications_screen.dart';
import 'package:billtracker/theme/billr_theme.dart';
import 'package:billtracker/theme/bill_card_tokens.dart';
import 'package:billtracker/utils/bill_urgency.dart';
import 'package:billtracker/utils/money_format.dart';
import 'package:billtracker/utils/category_lucide_icons.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:billtracker/widgets/bottom_nav.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Billr-style home: greeting, hero “left after bills”, summary cards, upcoming list.
///
/// **Month rule:** bills whose [Bill.nextDueDate] falls in the focused month count toward totals.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  /// Calendar month anchor (no month picker in Billr dashboard export).
  DateTime _monthAnchor() => DateTime(DateTime.now().year, DateTime.now().month);

  bool _inMonth(DateTime d, DateTime m) => d.year == m.year && d.month == m.month;

  List<Bill> _billsInMonthFor(List<Bill> all, DateTime month) =>
      all.where((b) => _inMonth(b.nextDueDate, month)).toList();

  List<Bill> _billsInMonth(List<Bill> all) => _billsInMonthFor(all, _monthAnchor());

  /// Unpaid bills due in [month] → "left after bills" vs monthly income.
  double _leftAfterBills(List<Bill> all, DateTime month, double incomeMonthly) {
    final unpaid = _billsInMonthFor(all, month).where((b) => !b.isPaid);
    final due = unpaid.fold<double>(0, (a, b) => a + b.amount);
    return incomeMonthly - due;
  }

  /// Export-style MoM pill under the hero figure ([AppText] / [AppColors] only).
  Widget _monthOverMonthTrendChip({
    required double leftThisMonth,
    required double leftPrevMonth,
  }) {
    const eps = 0.01;
    final delta = leftThisMonth - leftPrevMonth;
    if (delta.abs() < eps && leftThisMonth.abs() < eps) {
      return _TrendPill(
        background: AppColors.textMuted.withValues(alpha: 0.2),
        foreground: AppColors.textSecondary,
        icon: LucideIcons.minus,
        label: 'Same as last month',
      );
    }
    if (leftPrevMonth.abs() < eps) {
      final improved = leftThisMonth > eps;
      return _TrendPill(
        background: AppColors.success.withValues(alpha: 0.12),
        foreground: AppColors.success,
        icon: LucideIcons.arrowUpRight,
        label: improved ? 'Up from last month' : 'Same as last month',
      );
    }
    final deltaPct = (delta / leftPrevMonth.abs()) * 100;
    if (deltaPct >= 0.5) {
      return _TrendPill(
        background: AppColors.success.withValues(alpha: 0.12),
        foreground: AppColors.success,
        icon: LucideIcons.arrowUpRight,
        label: '${deltaPct.round()}% more than last month',
      );
    }
    if (deltaPct <= -0.5) {
      return _TrendPill(
        background: AppColors.warning.withValues(alpha: 0.12),
        foreground: AppColors.warning,
        icon: LucideIcons.arrowDownRight,
        label: '${(-deltaPct).round()}% less than last month',
      );
    }
    return _TrendPill(
      background: AppColors.textMuted.withValues(alpha: 0.2),
      foreground: AppColors.textSecondary,
      icon: LucideIcons.minus,
      label: 'Same as last month',
    );
  }

  String _greetingLine() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  String _displayName(String? firstName) {
    final t = firstName?.trim() ?? '';
    return t.isEmpty ? 'there' : t;
  }

  String _dueLine(Bill bill) {
    if (bill.isPaid) {
      return 'Paid · ${DateFormat.yMMMd().format(bill.nextDueDate)}';
    }
    final d = daysUntilDue(bill.nextDueDate);
    if (d < 0) return 'Overdue ${-d}d';
    if (d == 0) return 'Due today';
    return 'Due ${DateFormat.MMMd().format(bill.nextDueDate)}';
  }

  Future<void> _togglePaidFromRow(BuildContext context, Bill b) async {
    HapticFeedback.mediumImpact();
    final wasPaid = b.isPaid;
    await ref.read(billsProvider.notifier).togglePaid(b.id);
    if (!context.mounted) return;
    final overlayCtx = Navigator.of(context).overlay?.context;
    if (overlayCtx == null || !overlayCtx.mounted) return;
    if (wasPaid) {
      await AppFeedback.billMarkedUnpaid(overlayCtx);
    } else {
      await AppFeedback.billMarkedPaid(overlayCtx);
    }
  }

  (String statusLabel, Color statusColor) _statusForBill(Bill bill) {
    if (bill.isPaid) return ('PAID', AppColors.success);
    switch (billUrgency(bill)) {
      case BillUrgency.overdue:
        return ('OVERDUE', AppColors.danger);
      case BillUrgency.dueSoon:
        return ('DUE SOON', AppColors.warning);
      case BillUrgency.ok:
        return ('ON TRACK', AppColors.primaryLight);
      case BillUrgency.paid:
        return ('PAID', AppColors.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final user = ref.watch(userProfileProvider);
    ref.watch(categoriesProvider);
    final catNotifier = ref.read(categoriesProvider.notifier);

    final anchor = _monthAnchor();
    final prevAnchor = DateTime(anchor.year, anchor.month - 1);
    final inMonth = _billsInMonth(bills);
    final unpaidMonth = inMonth.where((b) => !b.isPaid).toList();
    final billsDueTotal = unpaidMonth.fold<double>(0, (a, b) => a + b.amount);
    final incomeMonthly = user == null ? 0.0 : monthlyIncomeEquivalent(user.incomeAmount, user.incomeFrequency);
    final left = incomeMonthly - billsDueTotal;
    final leftPrevMonth = _leftAfterBills(bills, prevAnchor, incomeMonthly);

    final currency = user?.currencyCode ?? 'USD';
    final money = NumberFormat.simpleCurrency(name: currency);
    final heroParts = currencyMainFractionParts(money, currency, left);
    final purpleParts = currencyMainFractionParts(money, currency, billsDueTotal);
    final greenParts = currencyMainFractionParts(money, currency, left);
    final billCount = unpaidMonth.length;
    final billCountLabel = '$billCount ${billCount == 1 ? 'bill' : 'bills'}';

    final upcoming = bills.where((b) => !b.isPaid).toList()
      ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));
    final slice = upcoming.take(8).toList();

    final displayName = _displayName(user?.firstName);
    final unreadCount = ref.watch(unreadInAppNotificationCountProvider);
    final topPad = MediaQuery.paddingOf(context).top + 20;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(0, topPad, 0, 120),
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    top: -80,
                    left: -40,
                    child: _HeaderRadialGlow(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_greetingLine(), style: AppText.label.copyWith(fontSize: 13)),
                                Text(
                                  displayName,
                                  style: AppText.title.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Tooltip(
                                  message: 'Ask Billie',
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        Navigator.of(context, rootNavigator: true)
                                            .push(billieFadeSlideRoute(const AskBillieScreen()));
                                      },
                                      customBorder: const CircleBorder(),
                                      child: Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: AppColors.card,
                                          shape: BoxShape.circle,
                                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                                        ),
                                        alignment: Alignment.center,
                                        child: const Icon(LucideIcons.messagesSquare, size: 18, color: AppColors.primaryLight),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Tooltip(
                                  message: unreadCount > 0 ? 'Notifications ($unreadCount unread)' : 'Notifications',
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        openNotificationsScreen(context);
                                      },
                                      customBorder: const CircleBorder(),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              color: AppColors.card,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.12)),
                                            ),
                                            alignment: Alignment.center,
                                            child: const Icon(LucideIcons.bell, size: 18, color: AppColors.primaryLight),
                                          ),
                                          if (unreadCount > 0)
                                            Positioned(
                                              right: 2,
                                              top: 2,
                                              child: IgnorePointer(
                                                child: Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.danger,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(color: AppColors.background, width: 2),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 36),
                        Text('LEFT AFTER BILLS', style: AppText.kicker.copyWith(fontSize: 12)),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              money.currencySymbol,
                              style: AppText.title.copyWith(fontSize: 20, color: AppColors.textSecondary),
                            ),
                            Text(heroParts.$1, style: AppText.hero),
                            if (heroParts.$2.isNotEmpty)
                              Text(
                                heroParts.$2,
                                style: AppText.title.copyWith(
                                  fontSize: 24,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _monthOverMonthTrendChip(leftThisMonth: left, leftPrevMonth: leftPrevMonth),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SummaryCardPurple(
                      label: 'Total bills this month',
                      currencySymbol: money.currencySymbol,
                      amount: purpleParts.$1,
                      cents: purpleParts.$2,
                      trailing: billCountLabel,
                    ),
                    const SizedBox(height: 14),
                    SummaryCardGreen(
                      currencySymbol: money.currencySymbol,
                      amount: greenParts.$1,
                      cents: greenParts.$2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SectionHeader(
                      title: 'Upcoming bills',
                      trailing: 'See all',
                      onTrailingTap: () => ref.read(shellTabIndexProvider.notifier).state = 1,
                    ),
                    if (slice.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'No upcoming bills. Tap + to add one.',
                          style: AppText.body.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                        ),
                      )
                    else
                      ...slice.map(
                        (b) {
                          final iconKey = catNotifier.byId(b.categoryId)?.iconKey ?? 'category';
                          final accent = billUrgencyAccentColor(b);
                          final st = _statusForBill(b);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Material(
                              color: Colors.transparent,
                              child: wrapBillRowInteractionHints(
                                context: context,
                                isPaid: b.isPaid,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => showBillFormSheet(context, existing: b),
                                  onLongPress: () => _togglePaidFromRow(context, b),
                                  child: BillRow(
                                    name: b.name,
                                    due: _dueLine(b),
                                    amount: b.amount,
                                    formattedAmount: formatMoneyAdaptive(currency, b.amount),
                                    icon: categoryLucideIcon(iconKey),
                                    color: accent,
                                    statusLabel: st.$1,
                                    statusColor: st.$2,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            right: 24,
            bottom: 108,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => showBillFormSheet(context),
                borderRadius: BorderRadius.circular(16),
                child: Ink(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withValues(alpha: 0.5), blurRadius: 30, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: const Icon(LucideIcons.plus, color: Colors.white, size: 26),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: BottomNav(
              active: 'home',
              onTabSelected: (id) {
                HapticFeedback.selectionClick();
                ref.read(shellTabIndexProvider.notifier).state = billrBottomNavToShellIndex(id);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendPill extends StatelessWidget {
  const _TrendPill({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  final Color background;
  final Color foreground;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppText.chip.copyWith(fontSize: 11, color: foreground, letterSpacing: 0),
          ),
        ],
      ),
    );
  }
}

/// Matches export dashboard radial wash (uses [AppColors.primary] only, no new palette).
class _HeaderRadialGlow extends StatelessWidget {
  const _HeaderRadialGlow();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 320,
        height: 320,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.45),
              AppColors.primary.withValues(alpha: 0.12),
              Colors.transparent,
            ],
            stops: const [0, 0.4, 0.7],
          ),
        ),
      ),
    );
  }
}
