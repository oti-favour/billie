// Create/update flow for a bill. Controllers live in State because forms are short-lived
// and we want predictable dispose() when the route pops.
import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:uuid/uuid.dart';

/// Add/Edit bill: captures recurrence, category, and per-bill reminder offset.
class BillFormScreen extends ConsumerStatefulWidget {
  const BillFormScreen({super.key, this.existing});

  final Bill? existing;

  @override
  ConsumerState<BillFormScreen> createState() => _BillFormScreenState();
}

class _BillFormScreenState extends ConsumerState<BillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late BillFrequency _frequency;
  late String _categoryId;
  late DateTime _dueDate;
  late int _reminderChoice;

  static const int _kReminderNone = -1;

  @override
  void initState() {
    super.initState();
    final seed = widget.existing;
    final prefs = ref.read(appPrefsProvider);
    _name = TextEditingController(text: seed?.name ?? '');
    _amount = TextEditingController(text: seed != null ? seed.amount.toStringAsFixed(2) : '');
    _frequency = seed?.frequency ?? BillFrequency.monthly;
    _categoryId = seed?.categoryId ?? DefaultCategoryIds.utilities;
    _dueDate = seed?.nextDueDate ?? DateTime.now();
    final rd = seed?.reminderDaysBeforeDue ?? prefs.defaultReminderDaysBeforeDue;
    _reminderChoice = rd ?? _kReminderNone;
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
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _addCustomCategory() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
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
    setState(() => _categoryId = id);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amount.text.trim());
    final reminderDays = _reminderChoice == _kReminderNone ? null : _reminderChoice;
    final bill = Bill(
      id: widget.existing?.id,
      name: _name.text.trim(),
      amount: amount,
      nextDueDate: DateTime(_dueDate.year, _dueDate.month, _dueDate.day),
      frequency: _frequency,
      categoryId: _categoryId,
      isPaid: widget.existing?.isPaid ?? false,
      reminderDaysBeforeDue: reminderDays,
      createdAt: widget.existing?.createdAt,
    );

    final notifier = ref.read(billsProvider.notifier);
    if (widget.existing == null) {
      await notifier.addBill(bill);
      if (mounted) await AppFeedback.billAdded(context);
    } else {
      await notifier.updateBill(bill);
      if (mounted) await AppFeedback.billUpdated(context);
    }
    if (mounted && reminderDays != null) {
      await AppFeedback.reminderSet(context, reminderDays);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final ok = await showDialog<bool>(
      context: context,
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
      await ref.read(billsProvider.notifier).deleteBill(existing.id);
      // Toast must show before popping this route — otherwise `context` is unmounted for Flushbar.
      if (mounted) {
        await AppFeedback.billDeleted(
          context,
          onUndo: () => ref.read(billsProvider.notifier).addBill(existing),
        );
      }
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final cats = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit bill' : 'Add bill'),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.headerGradientStart, AppColors.headerGradientDeep],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          if (isEdit)
            IconButton(
              tooltip: 'Delete bill',
              onPressed: _delete,
              icon: PhosphorIcon(PhosphorIconsRegular.trash, color: AppColors.textPrimary, size: 24),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          // ≥20px gutters match dashboard / settings so forms don’t feel tighter than the rest of Billie.
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Bill name',
                helperText: 'Something you’ll recognize at a glance (e.g. “Rent”, “Netflix”).',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Please enter a name';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
              decoration: const InputDecoration(
                labelText: 'Amount',
                helperText: 'Use the amount you actually pay each cycle.',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Enter an amount';
                final parsed = double.tryParse(value.trim());
                if (parsed == null || parsed <= 0) return 'Use a positive number';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<BillFrequency>(
              key: ValueKey(_frequency),
              value: _frequency,
              decoration: const InputDecoration(
                labelText: 'Frequency',
                helperText: 'We’ll roll the due date forward automatically when you mark it paid.',
              ),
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
              key: ValueKey(_categoryId),
              value: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              items: cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() => _categoryId = v ?? _categoryId),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addCustomCategory,
                icon: PhosphorIcon(PhosphorIconsRegular.plusCircle, color: AppColors.secondary, size: 20),
                label: const Text('Add custom category'),
              ),
            ),
            const SizedBox(height: 4),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Next due date'),
              subtitle: Text(DateFormat.yMMMd().format(_dueDate)),
              trailing: PhosphorIcon(PhosphorIconsRegular.calendarBlank, color: AppColors.textSecondary, size: 22),
              onTap: _pickDate,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              key: ValueKey(_reminderChoice),
              value: _reminderChoice,
              decoration: const InputDecoration(
                labelText: 'Remind me',
                helperText: 'Uses your default reminder time from Settings.',
              ),
              items: [
                const DropdownMenuItem(value: 1, child: Text('1 day before')),
                const DropdownMenuItem(value: 3, child: Text('3 days before')),
                const DropdownMenuItem(value: 7, child: Text('1 week before')),
                DropdownMenuItem(value: _kReminderNone, child: const Text('None')),
              ],
              onChanged: (v) => setState(() => _reminderChoice = v ?? _kReminderNone),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _save,
              child: Text(isEdit ? 'Save changes' : 'Save bill'),
            ),
          ],
        ),
      ),
    );
  }
}
