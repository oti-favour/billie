import 'package:billtracker/models/bill.dart';
import 'package:billtracker/navigation/billr_shell_nav.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/screens/bill_form_screen.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/theme/bill_card_tokens.dart';
import 'package:billtracker/utils/bill_urgency.dart';
import 'package:billtracker/utils/category_lucide_icons.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:billtracker/widgets/bottom_nav.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

enum _BillFilter { all, unpaid, paid, overdue }

/// Bills screen — Billr export layout: pill tabs, category cards, solid status pills.
class BillListScreen extends ConsumerStatefulWidget {
  const BillListScreen({super.key});

  @override
  ConsumerState<BillListScreen> createState() => _BillListScreenState();
}

class _BillListScreenState extends ConsumerState<BillListScreen> {
  _BillFilter _filter = _BillFilter.all;

  bool _matchesFilter(Bill b) {
    final u = billUrgency(b);
    switch (_filter) {
      case _BillFilter.all:
        return true;
      case _BillFilter.paid:
        return b.isPaid;
      case _BillFilter.unpaid:
        return !b.isPaid;
      case _BillFilter.overdue:
        return !b.isPaid && u == BillUrgency.overdue;
    }
  }

  static String _statusLabel(Bill b) {
    if (b.isPaid) return 'PAID';
    if (billUrgency(b) == BillUrgency.overdue) return 'OVERDUE';
    return 'UNPAID';
  }

  @override
  Widget build(BuildContext context) {
    final bills = ref.watch(billsProvider);
    final catNotifier = ref.read(categoriesProvider.notifier);
    final filtered = bills.where(_matchesFilter).toList()
      ..sort((a, b) => a.nextDueDate.compareTo(b.nextDueDate));

    final byCat = <String, List<Bill>>{};
    for (final b in filtered) {
      byCat.putIfAbsent(b.categoryId, () => []).add(b);
    }
    final catIds = byCat.keys.toList()
      ..sort((a, b) => (catNotifier.byId(a)?.name ?? a).compareTo(catNotifier.byId(b)?.name ?? b));

    final userCurrency = ref.watch(userProfileProvider)?.currencyCode ?? 'USD';
    final money = NumberFormat.simpleCurrency(name: userCurrency);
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
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Bills', style: AppText.h1.copyWith(fontSize: 26)),
                            Material(
                              color: AppColors.card,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Icon(LucideIcons.search, size: 16, color: AppColors.primaryLight),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _BillsFilterTabs(
                          selected: _filter,
                          onChanged: (f) => setState(() => _filter = f),
                        ),
                      ],
                    ),
                  ),
                  if (bills.isEmpty)
                    _BillsEmptyState(
                      onAdd: () => showBillFormSheet(context),
                    )
                  else if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                          border: Border.all(
                            width: billieCardGlassBorderSide.width,
                            color: billieCardGlassBorderSide.color,
                          ),
                          boxShadow: AppShadows.cardPurple,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(LucideIcons.filter, size: 48, color: AppColors.primaryLight),
                            const SizedBox(height: 16),
                            Text(
                              'Nothing here with this filter',
                              textAlign: TextAlign.center,
                              style: AppText.title.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try All or Unpaid, or add a new bill',
                              textAlign: TextAlign.center,
                              style: AppText.body.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...catIds.map(
                      (catId) => _CategoryBillGroup(
                        categoryId: catId,
                        bills: byCat[catId]!,
                        catNotifier: catNotifier,
                        money: money,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (bills.isNotEmpty)
            Positioned(
              right: 24,
              bottom: 108,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showBillFormSheet(context);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Ink(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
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
              active: 'bills',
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

class _BillsFilterTabs extends StatelessWidget {
  const _BillsFilterTabs({
    required this.selected,
    required this.onChanged,
  });

  final _BillFilter selected;
  final ValueChanged<_BillFilter> onChanged;

  static const _tabs = _BillFilter.values;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        children: List.generate(_tabs.length, (i) {
          final f = _tabs[i];
          final isActive = f == selected;
          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(f);
                },
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: isActive ? AppColors.primaryGradient : null,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _filterLabel(f),
                    style: AppText.chip.copyWith(
                      fontSize: 12,
                      letterSpacing: 0,
                      color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  String _filterLabel(_BillFilter f) => switch (f) {
        _BillFilter.all => 'All',
        _BillFilter.unpaid => 'Unpaid',
        _BillFilter.paid => 'Paid',
        _BillFilter.overdue => 'Overdue',
      };
}

class _CategoryBillGroup extends ConsumerWidget {
  const _CategoryBillGroup({
    required this.categoryId,
    required this.bills,
    required this.catNotifier,
    required this.money,
  });

  final String categoryId;
  final List<Bill> bills;
  final CategoriesNotifier catNotifier;
  final NumberFormat money;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cat = catNotifier.byId(categoryId);
    final title = (cat?.name ?? 'Other').toUpperCase();
    final dotColor = billUrgencyAccentColor(bills.first);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: dotColor),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: AppText.chip.copyWith(fontSize: 12, letterSpacing: 1, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Text(
                '${bills.length} bills',
                style: AppText.caption.copyWith(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: List.generate(bills.length, (i) {
                final b = bills[i];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.textPrimary.withValues(alpha: 0.04),
                      ),
                    _DismissibleBillRow(
                      bill: b,
                      money: money,
                      categoryDotColor: dotColor,
                      catNotifier: catNotifier,
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _DismissibleBillRow extends ConsumerWidget {
  const _DismissibleBillRow({
    required this.bill,
    required this.money,
    required this.categoryDotColor,
    required this.catNotifier,
  });

  final Bill bill;
  final NumberFormat money;
  final Color categoryDotColor;
  final CategoriesNotifier catNotifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconKey = catNotifier.byId(bill.categoryId)?.iconKey ?? 'category';
    final due = bill.isPaid
        ? 'Paid · ${DateFormat.MMMd().format(bill.nextDueDate)}'
        : 'Due ${DateFormat.MMMd().format(bill.nextDueDate)}';

    return Dismissible(
      key: ValueKey('bill-row-${bill.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        color: AppColors.danger.withValues(alpha: 0.35),
        child: Icon(LucideIcons.trash2, size: 22, color: AppColors.textPrimary),
      ),
      onDismissed: (_) {
        final copy = bill;
        ref.read(billsProvider.notifier).deleteBill(bill.id);
        AppFeedback.billDeleted(
          context,
          onUndo: () => ref.read(billsProvider.notifier).addBill(copy),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: wrapBillRowInteractionHints(
          context: context,
          isPaid: bill.isPaid,
          child: InkWell(
            onTap: () => showBillFormSheet(context, existing: bill),
            onLongPress: () async {
              HapticFeedback.mediumImpact();
              final wasPaid = bill.isPaid;
              await ref.read(billsProvider.notifier).togglePaid(bill.id);
              if (!context.mounted) return;
              final overlayCtx = Navigator.of(context).overlay?.context;
              if (overlayCtx == null || !overlayCtx.mounted) return;
              if (wasPaid) {
                await AppFeedback.billMarkedUnpaid(overlayCtx);
              } else {
                await AppFeedback.billMarkedPaid(overlayCtx);
              }
            },
            child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CategoryIcon(
                  icon: categoryLucideIcon(iconKey),
                  color: categoryDotColor,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bill.name, style: AppText.body.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(due, style: AppText.caption.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money.format(bill.amount),
                      style: AppText.title.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    BillStatusPill(label: _BillListScreenState._statusLabel(bill)),
                  ],
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}

class _BillsEmptyState extends StatelessWidget {
  const _BillsEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
      child: Column(
        children: [
          PhosphorIcon(PhosphorIconsDuotone.receipt, color: AppColors.primaryLight, size: 88, duotoneSecondaryColor: AppColors.primary),
          const SizedBox(height: 22),
          Text('No bills yet', style: AppText.h2.copyWith(fontSize: 22)),
          const SizedBox(height: 10),
          Text(
            'Tap + to add your first bill',
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 24),
          PillButton(label: 'Add a bill', onTap: onAdd),
        ],
      ),
    );
  }
}
