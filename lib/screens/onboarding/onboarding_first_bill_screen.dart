import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/screens/onboarding/onboarding_shell.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/utils/category_lucide_icons.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:uuid/uuid.dart';

/// Step 3 of 4 — first bill with export-style cards + category tiles.
class OnboardingFirstBillScreen extends ConsumerStatefulWidget {
  const OnboardingFirstBillScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  ConsumerState<OnboardingFirstBillScreen> createState() => _OnboardingFirstBillScreenState();
}

class _OnboardingFirstBillScreenState extends ConsumerState<OnboardingFirstBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'Electricity');
  final _amount = TextEditingController(text: '84.20');

  late String _categoryId;

  Color _categoryAccent(String id) {
    return switch (id) {
      DefaultCategoryIds.utilities => AppColors.warning,
      DefaultCategoryIds.rent => AppColors.success,
      DefaultCategoryIds.subscriptions => AppColors.primaryLight,
      DefaultCategoryIds.other => AppColors.primary,
      _ => AppColors.primaryLight,
    };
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

  @override
  void initState() {
    super.initState();
    _categoryId = DefaultCategoryIds.utilities;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  DateTime _defaultNextDue() {
    final n = DateTime.now();
    return DateTime(n.year, n.month + 1, 0);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = ref.read(appPrefsProvider);
    final amount = double.parse(_amount.text.trim());
    final bill = Bill(
      name: _name.text.trim(),
      amount: amount,
      nextDueDate: DateTime(_defaultNextDue().year, _defaultNextDue().month, _defaultNextDue().day),
      frequency: BillFrequency.monthly,
      categoryId: _categoryId,
      isPaid: false,
      reminderDaysBeforeDue: prefs.defaultReminderDaysBeforeDue,
    );
    await ref.read(billsProvider.notifier).addBill(bill);
    widget.onContinue();
  }

  Widget _billNameCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'BILL NAME',
            style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: _name,
            style: AppText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
          ),
        ],
      ),
    );
  }

  Widget _amountCard(String currencySymbol) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AMOUNT',
            style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currencySymbol,
                style: AppText.title.copyWith(fontSize: 14, color: AppColors.primaryLight, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextFormField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  style: AppText.h1.copyWith(fontSize: 26),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  validator: (v) {
                    final p = double.tryParse(v ?? '');
                    if (p == null || p <= 0) return 'Enter a valid amount';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = ref.watch(userProfileProvider)?.currencyCode ?? 'USD';
    final sym = NumberFormat.simpleCurrency(name: code).currencySymbol;
    final cats = ref.watch(categoriesProvider);

    return OnboardingFormShell(
      step: 3,
      total: 4,
      title: 'Add your first bill',
      sub: 'Start with something recurring — you can edit or add more anytime.',
      ctaLabel: 'Add bill',
      onCta: _save,
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _billNameCard(),
              const SizedBox(height: 12),
              _amountCard(sym),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: _pickCurrency,
                  child: Text(
                    'Currency: $code',
                    style: AppText.label.copyWith(color: AppColors.primaryLight),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'CATEGORY',
                  style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary),
                ),
              ),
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
                    return SizedBox(
                      width: 76,
                      child: _CategoryPickTile(
                        selected: selected,
                        icon: icon,
                        label: c.name,
                        color: accent,
                        onTap: () => setState(() => _categoryId = c.id),
                      ),
                    );
                  },
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addCustomCategory,
                  icon: Icon(LucideIcons.plusCircle, size: 18, color: AppColors.primaryLight),
                  label: Text('Add category', style: AppText.label.copyWith(color: AppColors.primaryLight)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPickTile extends StatelessWidget {
  const _CategoryPickTile({
    required this.selected,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary.withValues(alpha: 0.18) : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: selected ? Border.all(color: AppColors.primary) : null,
          ),
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppText.chip.copyWith(
                  fontSize: 10,
                  letterSpacing: 0,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
