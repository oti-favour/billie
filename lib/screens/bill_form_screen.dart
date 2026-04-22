// Add / edit bill as a modal bottom sheet (Billie UI). Use [showBillFormSheet] from FAB and lists.
import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/utils/category_lucide_icons.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:uuid/uuid.dart';

/// Presents add / edit bill in a rounded modal sheet (matches Billie “Add a bill” design).
Future<void> showBillFormSheet(BuildContext context, {Bill? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => _BillFormSheetBody(existing: existing),
  );
}

class _BillFormSheetBody extends ConsumerStatefulWidget {
  const _BillFormSheetBody({this.existing});

  final Bill? existing;

  @override
  ConsumerState<_BillFormSheetBody> createState() => _BillFormSheetBodyState();
}

class _BillFormSheetBodyState extends ConsumerState<_BillFormSheetBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  void _onAmountChanged() => setState(() {});
  late BillFrequency _frequency;
  late String _categoryId;
  late DateTime _dueDate;
  late int _reminderChoice;

  static const int _kReminderNone = -1;

  Bill? get _existing => widget.existing;

  /// Live row from store so paid toggles outside the sheet stay in sync.
  Bill? _liveBill(List<Bill> bills) {
    final e = _existing;
    if (e == null) return null;
    for (final b in bills) {
      if (b.id == e.id) return b;
    }
    return e;
  }

  @override
  void initState() {
    super.initState();
    final seed = _existing;
    final prefs = ref.read(appPrefsProvider);
    _name = TextEditingController(text: seed?.name ?? '');
    _amount = TextEditingController(text: seed != null ? seed.amount.toStringAsFixed(2) : '');
    _frequency = seed?.frequency ?? BillFrequency.monthly;
    _categoryId = seed?.categoryId ?? DefaultCategoryIds.utilities;
    _dueDate = seed?.nextDueDate ?? DateTime.now();
    final rd = seed?.reminderDaysBeforeDue ?? prefs.defaultReminderDaysBeforeDue;
    _reminderChoice = rd ?? _kReminderNone;
    _amount.addListener(_onAmountChanged);
  }

  @override
  void dispose() {
    _amount.removeListener(_onAmountChanged);
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  (String whole, String frac) _amountParts(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return ('', '');
    final dot = s.indexOf('.');
    if (dot < 0) return (s, '');
    return (s.substring(0, dot), s.substring(dot));
  }

  Widget _amountTypographyOverlay() {
    final t = _amount.text;
    final parts = _amountParts(t);
    final w = parts.$1;
    final f = parts.$2;
    if (t.trim().isEmpty) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('0', style: AppText.hero.copyWith(fontSize: 44, height: 1.02, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
          Text('.00', style: AppText.title.copyWith(fontSize: 26, height: 1.1, color: AppColors.textMuted, fontWeight: FontWeight.w700)),
        ],
      );
    }
    if (f.isEmpty) {
      return Text(
        w,
        style: AppText.hero.copyWith(fontSize: 44, height: 1.02, color: AppColors.textPrimary, fontWeight: FontWeight.w800),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(w, style: AppText.hero.copyWith(fontSize: 44, height: 1.02, color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
        Text(f, style: AppText.title.copyWith(fontSize: 26, height: 1.1, color: AppColors.textSecondary, fontWeight: FontWeight.w800)),
      ],
    );
  }

  InputDecoration _borderlessInputDecoration({String? hintText, TextStyle? hintStyle}) {
    return InputDecoration(
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      isDense: true,
      filled: false,
      contentPadding: EdgeInsets.zero,
      hintText: hintText,
      hintStyle: hintStyle,
    );
  }

  bool get _isRecurring => _frequency != BillFrequency.oneTime;

  String _frequencyTitle() {
    return switch (_frequency) {
      BillFrequency.monthly => 'Recurring monthly',
      BillFrequency.weekly => 'Recurring weekly',
      BillFrequency.yearly => 'Recurring yearly',
      BillFrequency.oneTime => 'One-time bill',
    };
  }

  String _frequencySubtitle() {
    return switch (_frequency) {
      BillFrequency.monthly => 'Auto-adds next month',
      BillFrequency.weekly => 'Auto-adds next week',
      BillFrequency.yearly => 'Auto-adds next year',
      BillFrequency.oneTime => 'Due only on this date',
    };
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      useRootNavigator: true,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickReminder() async {
    final choice = await showModalBottomSheet<int>(
      context: context,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('1 day before'), onTap: () => Navigator.pop(context, 1)),
            ListTile(title: const Text('3 days before'), onTap: () => Navigator.pop(context, 3)),
            ListTile(title: const Text('1 week before'), onTap: () => Navigator.pop(context, 7)),
            ListTile(title: const Text('None'), onTap: () => Navigator.pop(context, _kReminderNone)),
          ],
        ),
      ),
    );
    if (choice != null && mounted) setState(() => _reminderChoice = choice);
  }

  Future<void> _pickCurrency() async {
    final current = ref.read(userProfileProvider)?.currencyCode ?? defaultCurrencyCodeFromPlatform();
    final picked = await pickCurrencyCodeDialog(context, initialCode: current);
    if (picked == null || !mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 32));
    if (!mounted) return;
    await ref.read(userProfileProvider.notifier).ensureProfile(currencyCode: picked);
  }

  String _reminderLabel() {
    return switch (_reminderChoice) {
      1 => '1 day before',
      3 => '3 days before',
      7 => '1 week before',
      _ => 'None',
    };
  }

  Future<void> _addCustomCategory() async {
    final ctrl = TextEditingController();
    try {
      final name = await showDialog<String>(
        context: context,
        useRootNavigator: true,
        builder: (context) => AlertDialog(
          title: const Text('New category'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(labelText: 'Category name'),
            autofocus: true,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
          ],
        ),
      );
      if (name == null || name.isEmpty) return;
      final id = 'cat_custom_${const Uuid().v4()}';
      await ref.read(categoriesProvider.notifier).addCustom(
            BillCategoryEntry(id: id, name: name, iconKey: 'label', isCustom: true),
          );
      if (mounted) setState(() => _categoryId = id);
    } finally {
      final c = ctrl;
      WidgetsBinding.instance.addPostFrameCallback((_) => c.dispose());
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amount.text.trim());
    final reminderDays = _reminderChoice == _kReminderNone ? null : _reminderChoice;
    final billsNow = ref.read(billsProvider);
    final paidFromStore = _liveBill(billsNow)?.isPaid ?? false;
    final bill = Bill(
      id: _existing?.id,
      name: _name.text.trim(),
      amount: amount,
      nextDueDate: DateTime(_dueDate.year, _dueDate.month, _dueDate.day),
      frequency: _frequency,
      categoryId: _categoryId,
      isPaid: _existing == null ? false : paidFromStore,
      reminderDaysBeforeDue: reminderDays,
      createdAt: _existing?.createdAt,
    );

    final notifier = ref.read(billsProvider.notifier);
    final nav = Navigator.of(context);
    final overlayCtx = nav.overlay?.context;

    if (_existing == null) {
      await notifier.addBill(bill);
    } else {
      await notifier.updateBill(bill);
    }

    if (!mounted) return;
    nav.pop();

    if (overlayCtx != null && overlayCtx.mounted) {
      if (_existing == null) {
        await AppFeedback.billAdded(overlayCtx);
      } else {
        await AppFeedback.billUpdated(overlayCtx);
      }
      if (reminderDays != null && overlayCtx.mounted) {
        await AppFeedback.reminderSet(overlayCtx, reminderDays);
      }
    }
  }

  Future<void> _delete() async {
    final existing = _existing;
    if (existing == null) return;
    final ok = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: const Text('Delete bill?'),
        content: const Text('This removes the bill and cancels its reminders.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      if (!mounted) return;
      final nav = Navigator.of(context);
      final overlayCtx = nav.overlay?.context;
      await ref.read(billsProvider.notifier).deleteBill(existing.id);
      if (!mounted) return;
      nav.pop();
      if (overlayCtx != null && overlayCtx.mounted) {
        await AppFeedback.billDeleted(
          overlayCtx,
          onUndo: () => ref.read(billsProvider.notifier).addBill(existing),
        );
      }
    }
  }

  Color _categoryAccent(String id) {
    return switch (id) {
      DefaultCategoryIds.utilities => AppColors.warning,
      DefaultCategoryIds.rent => AppColors.success,
      DefaultCategoryIds.subscriptions => AppColors.primaryLight,
      DefaultCategoryIds.other => AppColors.primary,
      _ => AppColors.primaryLight,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _existing != null;
    final bills = ref.watch(billsProvider);
    final cats = ref.watch(categoriesProvider);
    final code = ref.watch(userProfileProvider)?.currencyCode ?? 'USD';
    final sym = NumberFormat.simpleCurrency(name: code).currencySymbol;
    final dueShort = DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).format(_dueDate);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxH = MediaQuery.sizeOf(context).height * 0.92;

    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Material(
          color: AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: maxH,
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isEdit ? 'Edit bill' : 'Add a bill',
                          style: AppText.h1.copyWith(fontSize: 20),
                        ),
                      ),
                      if (isEdit)
                        IconButton(
                          tooltip: 'Delete bill',
                          onPressed: _delete,
                          icon: Icon(LucideIcons.trash2, color: AppColors.danger, size: 20),
                        ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.primaryLight,
                        ),
                        icon: const Icon(LucideIcons.x, size: 20),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('AMOUNT', style: _fieldKicker(accent: true)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                            decoration: BoxDecoration(
                              color: AppColors.cardElevated,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.14)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  sym,
                                  style: AppText.h1.copyWith(fontSize: 22, color: AppColors.primaryLight, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Semantics(
                                    label: 'Bill amount',
                                    child: SizedBox(
                                      height: 52,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        alignment: Alignment.centerLeft,
                                        children: [
                                          TextFormField(
                                            controller: _amount,
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                                            cursorColor: AppColors.primaryLight,
                                            cursorWidth: 2.5,
                                            style: AppText.hero.copyWith(
                                              fontSize: 44,
                                              height: 1.02,
                                              color: Colors.transparent,
                                              fontWeight: FontWeight.w800,
                                            ),
                                            strutStyle: const StrutStyle(fontSize: 44, height: 1.02, forceStrutHeight: true),
                                            decoration: _borderlessInputDecoration(),
                                            validator: (value) {
                                              if (value == null || value.trim().isEmpty) return 'Enter an amount';
                                              final parsed = double.tryParse(value.trim());
                                              if (parsed == null || parsed <= 0) return 'Use a positive number';
                                              return null;
                                            },
                                          ),
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: _amountTypographyOverlay(),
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
                          ),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _pickCurrency,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(LucideIcons.banknote, size: 14, color: AppColors.textMuted),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Currency · $code',
                                      style: AppText.caption.copyWith(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _smallFieldCard(
                                  accentKicker: true,
                                  label: 'NAME',
                                  child: TextFormField(
                                    controller: _name,
                                    style: AppText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                                    cursorColor: AppColors.primaryLight,
                                    decoration: _borderlessInputDecoration(
                                      hintText: 'Electricity',
                                      hintStyle: AppText.title.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _pickDate,
                                    borderRadius: BorderRadius.circular(16),
                                    child: _smallFieldCard(
                                      label: 'DUE DATE',
                                      child: Row(
                                        children: [
                                          Icon(LucideIcons.calendarDays, size: 16, color: AppColors.textMuted),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              dueShort,
                                              style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text('CATEGORY', style: _fieldKicker()),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 100,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: cats.length,
                              separatorBuilder: (context, index) => const SizedBox(width: 10),
                              itemBuilder: (context, i) {
                                final c = cats[i];
                                final selected = _categoryId == c.id;
                                final icon = categoryLucideIcon(c.iconKey);
                                final accent = _categoryAccent(c.id);
                                return GestureDetector(
                                  onTap: () => setState(() => _categoryId = c.id),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: 76,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: selected ? AppColors.primary.withValues(alpha: 0.18) : AppColors.card,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: selected ? AppColors.primary : Colors.transparent,
                                        width: selected ? 1.5 : 1,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: accent.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Icon(icon, size: 18, color: accent),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          c.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppText.chip.copyWith(
                                            fontSize: 10,
                                            color: selected ? Colors.white : AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _addCustomCategory,
                              icon: Icon(LucideIcons.plusCircle, size: 16, color: AppColors.textSecondary),
                              label: Text('Add category', style: AppText.caption.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.1)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(LucideIcons.repeat, size: 18, color: AppColors.primaryLight),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_frequencyTitle(), style: AppText.title.copyWith(fontSize: 14)),
                                      const SizedBox(height: 2),
                                      Text(
                                        _frequencySubtitle(),
                                        style: AppText.caption.copyWith(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch.adaptive(
                                  value: _isRecurring,
                                  activeThumbColor: Colors.white,
                                  activeTrackColor: AppColors.primary,
                                  onChanged: (on) {
                                    setState(() {
                                      if (on) {
                                        _frequency = BillFrequency.monthly;
                                      } else {
                                        _frequency = BillFrequency.oneTime;
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                          if (_isRecurring) ...[
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _freqChip(BillFrequency.monthly, 'Monthly'),
                                _freqChip(BillFrequency.weekly, 'Weekly'),
                                _freqChip(BillFrequency.yearly, 'Yearly'),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _pickReminder,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  children: [
                                    Icon(LucideIcons.bell, size: 18, color: AppColors.textMuted),
                                    const SizedBox(width: 10),
                                    Text('Remind me', style: AppText.body.copyWith(fontSize: 13)),
                                    const Spacer(),
                                    Text(
                                      _reminderLabel(),
                                      style: AppText.caption.copyWith(color: AppColors.textSecondary),
                                    ),
                                    Icon(LucideIcons.chevronRight, size: 16, color: AppColors.textMuted),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (isEdit) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.1)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(LucideIcons.badgeCheck, size: 20, color: AppColors.success),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Paid for this cycle', style: AppText.title.copyWith(fontSize: 14)),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Recurring bills roll forward to the next due date',
                                          style: AppText.caption.copyWith(fontSize: 11, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch.adaptive(
                                    value: _liveBill(bills)?.isPaid ?? false,
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: AppColors.success,
                                    onChanged: (wantPaid) async {
                                      final live = _liveBill(bills);
                                      if (live == null) return;
                                      if (wantPaid == live.isPaid) return;
                                      HapticFeedback.selectionClick();
                                      await ref.read(billsProvider.notifier).togglePaid(live.id);
                                      if (!context.mounted) return;
                                      Bill? updated;
                                      for (final x in ref.read(billsProvider)) {
                                        if (x.id == live.id) {
                                          updated = x;
                                          break;
                                        }
                                      }
                                      if (updated == null) return;
                                      final u = updated;
                                      setState(() => _dueDate = u.nextDueDate);
                                      if (updated.isPaid) {
                                        await AppFeedback.billMarkedPaid(context);
                                      } else {
                                        await AppFeedback.billMarkedUnpaid(context);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + MediaQuery.paddingOf(context).bottom),
                  child: PillButton(
                    label: isEdit ? 'Save changes' : 'Add bill',
                    onTap: _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  TextStyle _fieldKicker({bool accent = false}) {
    return AppText.chip.copyWith(
      fontSize: 10,
      letterSpacing: 1.2,
      color: accent ? AppColors.primaryLight : AppColors.textMuted,
      fontWeight: FontWeight.w800,
    );
  }

  Widget _smallFieldCard({required String label, required Widget child, bool accentKicker = false}) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _fieldKicker(accent: accentKicker)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  Widget _freqChip(BillFrequency f, String label) {
    final selected = _frequency == f;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (v) {
        if (v) setState(() => _frequency = f);
      },
      showCheckmark: false,
      selectedColor: AppColors.primary.withValues(alpha: 0.35),
      backgroundColor: AppColors.card,
      side: BorderSide(color: selected ? AppColors.primary : AppColors.primaryLight.withValues(alpha: 0.2)),
      labelStyle: AppText.body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: selected ? Colors.white : AppColors.textSecondary,
      ),
    );
  }
}
