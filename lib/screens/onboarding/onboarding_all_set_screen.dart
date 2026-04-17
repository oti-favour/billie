import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Final reassurance + recap; completing onboarding flips the persisted gate.
class OnboardingAllSetScreen extends ConsumerWidget {
  const OnboardingAllSetScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProfileProvider);
    final bills = ref.watch(billsProvider);
    final t = Theme.of(context).textTheme;
    final money = NumberFormat.simpleCurrency(name: user?.currencyCode ?? 'USD');
    final incomeLabel = user == null
        ? '—'
        : '${money.format(user.incomeAmount)} ${user.incomeFrequency == IncomeFrequency.weekly ? '/ week' : '/ month'}';

    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          PhosphorIcon(
            PhosphorIconsDuotone.sparkle,
            size: 72,
            color: AppColors.accentMint,
            duotoneSecondaryColor: AppColors.secondary,
          ),
          const SizedBox(height: 24),
          Text('You’re all set!', textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Text(
            'Here’s what we saved:',
            textAlign: TextAlign.center,
            style: t.titleSmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Name: ${user?.firstName ?? '—'}', style: t.bodyLarge),
                  Text('Currency: ${user?.currencyCode ?? '—'}', style: t.bodyLarge),
                  Text('Income: $incomeLabel', style: t.bodyLarge),
                  Text('Bills saved: ${bills.length}', style: t.bodyLarge),
                ],
              ),
            ),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () async {
              await ref.read(appPrefsProvider.notifier).updateOnboardingCompleted(true);
              onFinish();
            },
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('Go to Dashboard'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
