import 'package:billtracker/models/bill.dart';
import 'package:billtracker/navigation/billie_routes.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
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

enum _BillFilter { all, unpaid, paid, overdue }

/// Bills grouped by category with filters, swipe-delete + undo, and premium list tiles.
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

    return ColoredBox(
      color: AppColors.background,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.headerGradientStart, AppColors.headerGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppDimens.radiusLg)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bills',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final f in _BillFilter.values)
                          FilterChip(
                            label: Text(_filterLabel(f)),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (bills.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _BillsEmptyState(onAdd: () => Navigator.of(context).push<void>(billieFadeSlideRoute(const BillFormScreen()))),
            )
          else if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimens.paddingScreen),
                  // Encouraging empty filter state: same card language as dashboard so it never reads like an error.
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                      border: Border.all(color: AppColors.outlineMuted),
                      boxShadow: AppShadows.cardPurple,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PhosphorIcon(PhosphorIconsDuotone.funnel, color: AppColors.secondary, size: 56, duotoneSecondaryColor: AppColors.primary),
                        const SizedBox(height: 16),
                        Text(
                          'Nothing here with this filter',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try All or Unpaid, or add a new bill with +',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 120),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final catId = catIds[index];
                    final group = byCat[catId]!;
                    final catName = catNotifier.byId(catId)?.name ?? 'Other';
                    // Running index so list tiles can stagger like the dashboard (100ms spec).
                    final baseIndex = catIds.take(index).fold<int>(0, (sum, id) => sum + byCat[id]!.length);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(bottom: 12, top: index == 0 ? 0 : 22),
                          child: Text(
                            catName.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                          ),
                        ),
                        ...group.asMap().entries.map(
                          (e) => _SwipeBillCard(
                            bill: e.value,
                            money: money,
                            catNotifier: catNotifier,
                            urgencyAccent: billUrgencyAccentColor(e.value),
                            entranceIndex: baseIndex + e.key,
                          ),
                        ),
                      ],
                    );
                  },
                  childCount: catIds.length,
                ),
              ),
            ),
        ],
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

class _BillsEmptyState extends StatelessWidget {
  const _BillsEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PhosphorIcon(PhosphorIconsDuotone.receipt, color: AppColors.secondary, size: 88, duotoneSecondaryColor: AppColors.primary),
            const SizedBox(height: 22),
            Text('No bills yet', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Text(
              'Tap + to add your first bill',
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: PhosphorIcon(PhosphorIconsFill.plus, color: AppColors.textPrimary, size: 20),
              label: const Text('Add a bill'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeBillCard extends ConsumerStatefulWidget {
  const _SwipeBillCard({
    required this.bill,
    required this.money,
    required this.catNotifier,
    required this.urgencyAccent,
    required this.entranceIndex,
  });

  final Bill bill;
  final NumberFormat money;
  final CategoriesNotifier catNotifier;
  final Color urgencyAccent;
  final int entranceIndex;

  @override
  ConsumerState<_SwipeBillCard> createState() => _SwipeBillCardState();
}

class _SwipeBillCardState extends ConsumerState<_SwipeBillCard> with SingleTickerProviderStateMixin {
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

  Future<void> _markPaid() async {
    await HapticFeedback.lightImpact();
    await _checkPop.forward(from: 0);
    await ref.read(billsProvider.notifier).markPaid(widget.bill.id);
    if (mounted) await AppFeedback.billMarkedPaid(context);
  }

  @override
  Widget build(BuildContext context) {
    final icon = categoryPhosphorIcon(widget.catNotifier.byId(widget.bill.categoryId)?.iconKey ?? 'category');

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Dismissible(
        key: ValueKey('dismiss-${widget.bill.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 22),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          ),
          child: PhosphorIcon(PhosphorIconsRegular.trash, color: AppColors.textPrimary, size: 28),
        ),
        onDismissed: (_) {
          final copy = widget.bill;
          ref.read(billsProvider.notifier).deleteBill(widget.bill.id);
          AppFeedback.billDeleted(
            context,
            onUndo: () => ref.read(billsProvider.notifier).addBill(copy),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).push<void>(
                  billieFadeSlideRoute(BillFormScreen(existing: widget.bill)),
                ),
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
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: billCategoryIconDecoration(widget.urgencyAccent),
                            child: PhosphorIcon(
                              icon,
                              color: billCategoryIconForeground(widget.urgencyAccent),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                                  'Due ${DateFormat.yMMMd().format(widget.bill.nextDueDate)} • ${_freq(widget.bill.frequency)}',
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
                              scale: Tween<double>(begin: 1, end: 1.28).animate(
                                CurvedAnimation(parent: _checkPop, curve: Curves.easeOutBack),
                              ),
                              child: IconButton(
                                tooltip: 'Mark paid',
                                onPressed: _markPaid,
                                icon: PhosphorIcon(PhosphorIconsFill.checkCircle, color: AppColors.success, size: 26),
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
                      child: ColoredBox(color: widget.urgencyAccent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 360.ms, delay: (120 + widget.entranceIndex * 100).ms)
        .slideY(begin: 0.06, curve: Curves.easeOutCubic);
  }

  String _freq(BillFrequency f) => switch (f) {
        BillFrequency.monthly => 'Monthly',
        BillFrequency.weekly => 'Weekly',
        BillFrequency.yearly => 'Yearly',
        BillFrequency.oneTime => 'One-time',
      };
}
