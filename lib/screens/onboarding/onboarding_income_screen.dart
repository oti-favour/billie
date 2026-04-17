import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Income capture: we normalize weekly → monthly for comparisons in Dashboard / Insights.
class OnboardingIncomeScreen extends ConsumerStatefulWidget {
  const OnboardingIncomeScreen({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  ConsumerState<OnboardingIncomeScreen> createState() => _OnboardingIncomeScreenState();
}

class _OnboardingIncomeScreenState extends ConsumerState<OnboardingIncomeScreen> {
  final _amount = TextEditingController();
  IncomeFrequency _freq = IncomeFrequency.monthly;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final parsed = double.tryParse(_amount.text.trim());
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a positive income amount')));
      return;
    }
    await ref.read(userProfileProvider.notifier).ensureProfile(
          incomeAmount: parsed,
          incomeFrequency: _freq,
        );
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingScreen),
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
          const SizedBox(height: 16),
          Text('Let’s talk income', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'So we can show how much you have left after bills — your numbers stay on this device only.',
            style: t.bodyMedium?.copyWith(color: Colors.white60, height: 1.4),
          ),
          const SizedBox(height: 20),
          SegmentedButton<IncomeFrequency>(
            segments: const [
              ButtonSegment(value: IncomeFrequency.monthly, label: Text('Monthly')),
              ButtonSegment(value: IncomeFrequency.weekly, label: Text('Weekly')),
            ],
            selected: {_freq},
            onSelectionChanged: (s) => setState(() => _freq = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
            decoration: InputDecoration(
              labelText: _freq == IncomeFrequency.monthly ? 'Monthly income' : 'Weekly income',
              helperText: 'You can update this later in Settings.',
            ),
          ),
          const Spacer(),
          FilledButton(onPressed: _submit, child: const Text('Next')),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
