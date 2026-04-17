import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/services/hive_bootstrap.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Profile + reminder defaults + destructive reset — kept calm and explicit on purpose.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appPrefsProvider);
    final user = ref.watch(userProfileProvider);
    final t = Theme.of(context).textTheme;

    // Full-bleed dark canvas so list sections don’t float on the default Material scaffold color.
    return ColoredBox(
      color: AppColors.background,
      child: CustomScrollView(
        slivers: [
        SliverAppBar(
          pinned: true,
          title: const Text('Settings'),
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
          padding: const EdgeInsets.fromLTRB(AppDimens.paddingScreen, 20, AppDimens.paddingScreen, 36),
          sliver: SliverList.list(
            children: [
              Text('PROFILE', style: t.labelSmall?.copyWith(letterSpacing: 1.2, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Name'),
                      subtitle: Text(user?.firstName.isNotEmpty == true ? user!.firstName : '—'),
                      trailing: PhosphorIcon(PhosphorIconsRegular.pencilSimple, color: AppColors.textSecondary, size: 22),
                      onTap: () => _editName(context, ref),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Currency'),
                      subtitle: Text(user?.currencyCode ?? '—'),
                      trailing: PhosphorIcon(PhosphorIconsRegular.caretDown, color: AppColors.textSecondary, size: 22),
                      onTap: () => _editCurrency(context, ref),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Income'),
                      subtitle: Text(user == null ? '—' : '${user.incomeAmount} (${user.incomeFrequency.name})'),
                      trailing: PhosphorIcon(PhosphorIconsRegular.pencilSimple, color: AppColors.textSecondary, size: 22),
                      onTap: () => _editIncome(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('REMINDERS', style: t.labelSmall?.copyWith(letterSpacing: 1.2, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: SwitchListTile(
                  title: const Text('Enable reminders'),
                  subtitle: const Text('Master switch for scheduled bill notifications.'),
                  value: prefs.remindersEnabled,
                  onChanged: (v) => ref.read(appPrefsProvider.notifier).set(prefs.copyWith(remindersEnabled: v)),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Default reminder lead time'),
                      subtitle: Text(_reminderSubtitle(prefs.defaultReminderDaysBeforeDue)),
                      onTap: prefs.remindersEnabled ? () => _pickDefaultReminder(context, ref, prefs) : null,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Reminder time'),
                      subtitle: Text(_formatTime(prefs)),
                      onTap: prefs.remindersEnabled
                          ? () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(hour: prefs.reminderHour, minute: prefs.reminderMinute),
                              );
                              if (picked != null) {
                                await ref.read(appPrefsProvider.notifier).set(
                                      prefs.copyWith(reminderHour: picked.hour, reminderMinute: picked.minute),
                                    );
                              }
                            }
                          : null,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Test notification permission'),
                      subtitle: const Text('Opens the system prompt if needed.'),
                      onTap: () => ref.read(notificationServiceProvider).requestPermissionsIfNeeded(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('DATA', style: t.labelSmall?.copyWith(letterSpacing: 1.2, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                color: AppColors.danger.withValues(alpha: 0.12),
                child: ListTile(
                  title: const Text('Clear all data'),
                  subtitle: const Text('Removes bills, profile, and resets onboarding. Categories are re-seeded.'),
                  trailing: PhosphorIcon(PhosphorIconsRegular.trash, color: AppColors.danger, size: 24),
                  onTap: () => _confirmWipe(context, ref),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Billie stores everything on-device with Hive. Uninstalling the app may erase data depending on your OS.',
                style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ],
      ),
    );
  }

  String _formatTime(AppPrefs settings) {
    final h = settings.reminderHour.toString().padLeft(2, '0');
    final m = settings.reminderMinute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _reminderSubtitle(int? d) {
    if (d == null) return 'None (new bills start with no reminder)';
    return '$d day(s) before due date';
  }

  Future<void> _pickDefaultReminder(BuildContext context, WidgetRef ref, AppPrefs prefs) async {
    final choice = await showModalBottomSheet<int?>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Default for new bills')),
            ListTile(title: const Text('None'), onTap: () => Navigator.pop(context, null)),
            ListTile(title: const Text('1 day before'), onTap: () => Navigator.pop(context, 1)),
            ListTile(title: const Text('3 days before'), onTap: () => Navigator.pop(context, 3)),
            ListTile(title: const Text('1 week before'), onTap: () => Navigator.pop(context, 7)),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (choice == null) {
      await ref.read(appPrefsProvider.notifier).set(prefs.copyWith(clearDefaultReminderDays: true));
    } else {
      await ref.read(appPrefsProvider.notifier).set(prefs.copyWith(defaultReminderDaysBeforeDue: choice));
    }
  }

  Future<void> _editName(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController(text: ref.read(userProfileProvider)?.firstName ?? '');
    final ok = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'First name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (ok != null && ok.isNotEmpty) {
      await ref.read(userProfileProvider.notifier).ensureProfile(firstName: ok);
    }
  }

  Future<void> _editCurrency(BuildContext context, WidgetRef ref) async {
    var code = ref.read(userProfileProvider)?.currencyCode ?? defaultCurrencyCodeFromPlatform();
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setSt) => AlertDialog(
          title: const Text('Currency'),
          content: DropdownButtonFormField<String>(
            value: code,
            items: commonCurrencyCodes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setSt(() => code = v ?? code),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                ref.read(userProfileProvider.notifier).ensureProfile(currencyCode: code);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editIncome(BuildContext context, WidgetRef ref) async {
    final user = ref.read(userProfileProvider);
    final amountCtrl = TextEditingController(text: user?.incomeAmount.toString() ?? '');
    var freq = user?.incomeFrequency ?? IncomeFrequency.monthly;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setSt) => AlertDialog(
          title: const Text('Income'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<IncomeFrequency>(
                segments: const [
                  ButtonSegment(value: IncomeFrequency.monthly, label: Text('Monthly')),
                  ButtonSegment(value: IncomeFrequency.weekly, label: Text('Weekly')),
                ],
                selected: {freq},
                onSelectionChanged: (s) => setSt(() => freq = s.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final v = double.tryParse(amountCtrl.text.trim());
                Navigator.pop(context);
                if (v != null && v > 0) {
                  ref.read(userProfileProvider.notifier).ensureProfile(incomeAmount: v, incomeFrequency: freq);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erase everything?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Erase')),
        ],
      ),
    );
    if (ok == true) {
      await wipeBillieHive();
      ref.read(appPrefsProvider.notifier).reloadFromStore();
      ref.read(userProfileProvider.notifier).reloadFromStore();
      ref.read(categoriesProvider.notifier).reloadFromStore();
      await ref.read(billsProvider.notifier).reloadFromStore();
      if (context.mounted) {
        await AppFeedback.allDataCleared(context);
      }
    }
  }
}
