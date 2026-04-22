import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/models/user_profile.dart';
import 'package:billtracker/navigation/billr_shell_nav.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/categories_provider.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/services/hive_bootstrap.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:billtracker/widgets/app_feedback.dart';
import 'package:billtracker/widgets/bottom_nav.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Profile, reminders, and data — Billr layout (matches `flutter_export` Settings).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// UI-only toggle (no backend); matches export “Weekly summary”.
  bool _weeklySummaryEnabled = true;

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appPrefsProvider);
    final user = ref.watch(userProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.background,
              child: SafeArea(
                bottom: false,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 120),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                      child: Text('Settings', style: AppText.h1.copyWith(fontSize: 26)),
                    ),
                    _profileHeader(user),
                    _section(
                      'PROFILE',
                      [
                        ChevronRow(
                          icon: LucideIcons.user,
                          label: 'Full name',
                          value: _displayName(user),
                          onTap: () => _editName(context),
                        ),
                        ChevronRow(
                          icon: LucideIcons.mail,
                          label: 'Email',
                          value: 'Not stored on this device',
                          onTap: () => _showEmailInfo(context),
                        ),
                        ChevronRow(
                          icon: LucideIcons.dollarSign,
                          label: 'Monthly income',
                          value: _incomeValue(user),
                          color: AppColors.success,
                          onTap: () => _editIncome(context),
                        ),
                      ],
                    ),
                    _section(
                      'REMINDERS',
                      [
                        ChevronRow(
                          icon: LucideIcons.bell,
                          label: 'Push notifications',
                          toggle: true,
                          on: prefs.remindersEnabled,
                          onToggleChanged: (v) => ref.read(appPrefsProvider.notifier).set(prefs.copyWith(remindersEnabled: v)),
                        ),
                        ChevronRow(
                          icon: LucideIcons.clock,
                          label: 'Remind me',
                          value: _remindMeValue(prefs),
                          color: AppColors.warning,
                          onTap: prefs.remindersEnabled ? () => _pickDefaultReminder(context, prefs) : null,
                        ),
                        ChevronRow(
                          icon: LucideIcons.calendar,
                          label: 'Weekly summary',
                          toggle: true,
                          on: _weeklySummaryEnabled,
                          color: AppColors.primary,
                          onToggleChanged: (v) => setState(() => _weeklySummaryEnabled = v),
                        ),
                      ],
                    ),
                    _section(
                      'DATA',
                      [
                        ChevronRow(
                          icon: LucideIcons.download,
                          label: 'Export data',
                          value: 'CSV or JSON',
                          onTap: () => _showExportSoon(context),
                        ),
                        ChevronRow(
                          icon: LucideIcons.trash2,
                          label: 'Clear history',
                          color: AppColors.danger,
                          onTap: () => _confirmWipe(context),
                        ),
                        ChevronRow(
                          icon: LucideIcons.logOut,
                          label: 'Sign out',
                          color: AppColors.danger,
                          onTap: () => _showSignOutInfo(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: BottomNav(
              active: 'settings',
              onTabSelected: (id) {
                ref.read(shellTabIndexProvider.notifier).state = billrBottomNavToShellIndex(id);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileHeader(UserProfile? user) {
    final name = _displayName(user);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.card, Color(0xFF2A1A4A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials(user?.firstName ?? ''),
                style: AppText.title.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    'Local profile — no cloud account',
                    style: AppText.caption.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      'PRO MEMBER',
                      style: AppText.chip.copyWith(color: AppColors.primaryLight, fontSize: 9, letterSpacing: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppText.chip.copyWith(fontSize: 11, letterSpacing: 1, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: List.generate(rows.length, (i) {
                return Container(
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : Border(
                            top: BorderSide(color: Colors.white.withValues(alpha: 0.04)),
                          ),
                  ),
                  child: rows[i],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  static String _displayName(UserProfile? user) {
    final n = user?.firstName.trim() ?? '';
    if (n.isEmpty) return 'User';
    return n;
  }

  static String _initials(String name) {
    final t = name.trim();
    if (t.isEmpty) return '?';
    final parts = t.split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    if (t.length >= 2) return t.substring(0, 2).toUpperCase();
    return t[0].toUpperCase();
  }

  String _incomeValue(UserProfile? user) {
    if (user == null || user.incomeAmount <= 0) return '—';
    final fmt = NumberFormat.simpleCurrency(name: user.currencyCode);
    final s = fmt.format(user.incomeAmount);
    if (user.incomeFrequency == IncomeFrequency.weekly) {
      return '$s (weekly)';
    }
    return '$s (monthly)';
  }

  String _remindMeValue(AppPrefs prefs) {
    final d = prefs.defaultReminderDaysBeforeDue;
    if (d == null) return 'None';
    if (d == 1) return '1 day before due';
    if (d == 3) return '3 days before due';
    if (d == 7) return '1 week before due';
    return '$d days before due';
  }

  Future<void> _pickDefaultReminder(BuildContext context, AppPrefs prefs) async {
    final choice = await showModalBottomSheet<int?>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Remind me')),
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

  Future<void> _editName(BuildContext context) async {
    final ctrl = TextEditingController(text: ref.read(userProfileProvider)?.firstName ?? '');
    final ok = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Full name')),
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

  Future<void> _editCurrency(BuildContext context) async {
    final current = ref.read(userProfileProvider)?.currencyCode ?? defaultCurrencyCodeFromPlatform();
    final picked = await pickCurrencyCodeDialog(context, initialCode: current);
    if (picked == null || !context.mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 32));
    if (!context.mounted) return;
    await ref.read(userProfileProvider.notifier).ensureProfile(currencyCode: picked);
  }

  Future<void> _editIncome(BuildContext context) async {
    final user = ref.read(userProfileProvider);
    final amountCtrl = TextEditingController(text: user?.incomeAmount.toString() ?? '');
    var freq = user?.incomeFrequency ?? IncomeFrequency.monthly;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setSt) => AlertDialog(
          title: const Text('Income'),
          content: SingleChildScrollView(
            child: Column(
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
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _editCurrency(context);
                  },
                  icon: const Icon(Icons.currency_exchange, size: 18),
                  label: const Text('Change currency'),
                ),
              ],
            ),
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

  void _showEmailInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Email'),
        content: const Text(
          'Billie keeps your data on this device. There is no sign-in email stored for this build.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _showExportSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export is not available yet.')),
    );
  }

  void _showSignOutInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out'),
        content: const Text(
          'There is no cloud account to sign out of. Use Clear history if you want to remove local bills and profile data.',
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  Future<void> _confirmWipe(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This removes bills, profile, and resets onboarding. Categories are re-seeded. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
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
