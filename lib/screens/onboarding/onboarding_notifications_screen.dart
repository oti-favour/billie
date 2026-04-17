import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Permission moment: explain value *before* invoking the OS dialog (trust + comprehension).
class OnboardingNotificationsScreen extends ConsumerWidget {
  const OnboardingNotificationsScreen({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              icon: PhosphorIcon(PhosphorIconsRegular.arrowLeft, color: AppColors.textPrimary, size: 26),
            ),
          ),
          const SizedBox(height: 16),
          // Paper-plane + clock vibe of “scheduled send”, expressed in Phosphor’s duotone style.
          PhosphorIcon(
            PhosphorIconsDuotone.paperPlaneTilt,
            size: 72,
            color: AppColors.primary,
            duotoneSecondaryColor: AppColors.secondary,
          ),
          const SizedBox(height: 24),
          Text('Stay ahead with reminders', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            'We’ll remind you before anything is due so you’re never caught off guard. '
            'You can turn this off later in Settings.',
            style: t.bodyLarge?.copyWith(color: Colors.white70, height: 1.45),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () async {
              await ref.read(notificationServiceProvider).requestPermissionsIfNeeded();
              await ref.read(billsProvider.notifier).reloadFromStore();
              onContinue();
            },
            child: const Text('Enable reminders'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onContinue,
            child: const Text('Maybe later'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
