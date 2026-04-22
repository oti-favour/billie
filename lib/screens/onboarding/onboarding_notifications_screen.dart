import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/screens/onboarding/onboarding_shell.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Step 4 of 4 — notification value prop + permission CTA (export layout).
///
/// Toggle rows are presentation-only; scheduling still follows [AppPrefs] after onboarding.
class OnboardingNotificationsScreen extends ConsumerStatefulWidget {
  const OnboardingNotificationsScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  ConsumerState<OnboardingNotificationsScreen> createState() => _OnboardingNotificationsScreenState();
}

class _OnboardingNotificationsScreenState extends ConsumerState<OnboardingNotificationsScreen> {
  bool _twoDaysBefore = true;
  bool _dayOf = true;
  bool _overdue = false;

  Future<void> _enable() async {
    await ref.read(notificationServiceProvider).requestPermissionsIfNeeded();
    await ref.read(billsProvider.notifier).reloadFromStore();
    if (mounted) widget.onContinue();
  }

  Widget _toggleRow(String label, bool enabled, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(LucideIcons.check, size: 14, color: enabled ? AppColors.success : AppColors.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: AppText.body.copyWith(
                fontSize: 12,
                color: enabled ? Colors.white : AppColors.textMuted,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => onChanged(!enabled),
            child: Container(
              width: 32,
              height: 20,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: enabled ? AppColors.primary : AppColors.cardElevated,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Align(
                alignment: enabled ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingFormShell(
      step: 4,
      total: 4,
      title: 'Enable notifications?',
      sub: 'We\'ll remind you 2 days before bills are due — never miss one again.',
      ctaLabel: 'Enable notifications',
      onCta: _enable,
      body: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(LucideIcons.bellRing, size: 32, color: Colors.white),
                ),
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.danger,
                      border: Border.all(color: AppColors.card, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Smart reminders', style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              'Get a gentle ping before due dates. No spam, ever.',
              textAlign: TextAlign.center,
              style: AppText.label.copyWith(fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 20),
            _toggleRow('2 days before due', _twoDaysBefore, (v) => setState(() => _twoDaysBefore = v)),
            _toggleRow('Day of due date', _dayOf, (v) => setState(() => _dayOf = v)),
            _toggleRow('Overdue alert', _overdue, (v) => setState(() => _overdue = v)),
          ],
        ),
      ),
    );
  }
}
