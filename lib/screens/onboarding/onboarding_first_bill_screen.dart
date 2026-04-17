import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Forces a first bill so users never land on an empty dashboard (“guided” onboarding).
class OnboardingFirstBillScreen extends ConsumerStatefulWidget {
  const OnboardingFirstBillScreen({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  ConsumerState<OnboardingFirstBillScreen> createState() => _OnboardingFirstBillScreenState();
}

class _OnboardingFirstBillScreenState extends ConsumerState<OnboardingFirstBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  late String _categoryId;
  BillFrequency _frequency = BillFrequency.monthly;
  DateTime _due = DateTime.now();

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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _due = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final prefs = ref.read(appPrefsProvider);
    final amount = double.parse(_amount.text.trim());
    final bill = Bill(
      name: _name.text.trim(),
      amount: amount,
      nextDueDate: DateTime(_due.year, _due.month, _due.day),
      frequency: _frequency,
      categoryId: _categoryId,
      isPaid: false,
      reminderDaysBeforeDue: prefs.defaultReminderDaysBeforeDue,
    );
    await ref.read(billsProvider.notifier).addBill(bill);
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingScreen),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: widget.onBack,
                icon: PhosphorIcon(PhosphorIconsRegular.arrowLeft, color: AppColors.textPrimary, size: 26),
              ),
            ),
            const SizedBox(height: 8),
            Text('Add your first bill', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'We’ll build your dashboard around this — you can add more anytime.',
              style: t.bodyMedium?.copyWith(color: Colors.white60),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Bill name'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                    decoration: const InputDecoration(labelText: 'Amount'),
                    validator: (v) {
                      final p = double.tryParse(v ?? '');
                      if (p == null || p <= 0) return 'Enter a valid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<BillFrequency>(
                    value: _frequency,
                    decoration: const InputDecoration(labelText: 'How often?'),
                    items: const [
                      DropdownMenuItem(value: BillFrequency.monthly, child: Text('Monthly')),
                      DropdownMenuItem(value: BillFrequency.weekly, child: Text('Weekly')),
                      DropdownMenuItem(value: BillFrequency.yearly, child: Text('Yearly')),
                      DropdownMenuItem(value: BillFrequency.oneTime, child: Text('One-time')),
                    ],
                    onChanged: (v) => setState(() => _frequency = v ?? BillFrequency.monthly),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _categoryId,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (v) => setState(() => _categoryId = v ?? _categoryId),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Due date'),
                    subtitle: Text(DateFormat.yMMMd().format(_due)),
                    trailing: PhosphorIcon(PhosphorIconsRegular.calendarBlank, color: AppColors.textSecondary, size: 24),
                    onTap: _pickDate,
                  ),
                ],
              ),
            ),
            FilledButton(onPressed: _save, child: const Text('Save & continue')),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
