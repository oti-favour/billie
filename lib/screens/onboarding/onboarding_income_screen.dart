import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/screens/onboarding/onboarding_shell.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Step 2 of 4 — monthly income card + quick amounts (export layout).
class OnboardingIncomeScreen extends ConsumerStatefulWidget {
  const OnboardingIncomeScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  ConsumerState<OnboardingIncomeScreen> createState() => _OnboardingIncomeScreenState();
}

class _OnboardingIncomeScreenState extends ConsumerState<OnboardingIncomeScreen> {
  static const _quick = [3000.0, 4500.0, 6000.0];

  late double _amount;
  int _selectedPill = 1;

  @override
  void initState() {
    super.initState();
    _amount = _quick[1];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final existing = ref.read(userProfileProvider)?.incomeAmount ?? 0;
      if (existing > 0) {
        final idx = _quick.indexWhere((q) => (q - existing).abs() < 0.01);
        setState(() {
          _amount = existing;
          _selectedPill = idx >= 0 ? idx : -1;
        });
      }
    });
  }

  String _currencyCode() {
    return ref.watch(userProfileProvider)?.currencyCode ?? defaultCurrencyCodeFromPlatform();
  }

  String _symbolFor(String code) {
    return NumberFormat.simpleCurrency(name: code).currencySymbol;
  }

  String _wholePart() {
    final t = _amount.floor();
    return NumberFormat('#,##0', 'en_US').format(t);
  }

  String _decimalPart() {
    final cents = ((_amount - _amount.floor()) * 100).round().clamp(0, 99);
    return '.${cents.toString().padLeft(2, '0')}';
  }

  String _pillLabel(double v) {
    final code = _currencyCode();
    final sym = _symbolFor(code);
    final whole = NumberFormat('#,##0', 'en_US').format(v.floor());
    return '$sym$whole';
  }

  Future<void> _editAmountDialog() async {
    final ctrl = TextEditingController(text: _amount.toString());
    final parsed = await showDialog<double>(
      context: context,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: const Text('Monthly income'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, double.tryParse(ctrl.text.trim())),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    // Never dispose the controller synchronously when the dialog route returns — the TextField
    // can still be unmounting (framework.dart `_dependents.isEmpty` assert). Defer dispose + setState.
    final p = parsed;
    final newAmount = (mounted && p != null && p > 0) ? p : null;
    final c = ctrl;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.dispose();
      if (newAmount != null && mounted) {
        setState(() {
          _amount = newAmount;
          final idx = _quick.indexWhere((q) => (q - newAmount).abs() < 0.01);
          _selectedPill = idx >= 0 ? idx : -1;
        });
      }
    });
  }

  Future<void> _pickCurrency() async {
    final current = ref.read(userProfileProvider)?.currencyCode ?? defaultCurrencyCodeFromPlatform();
    final picked = await pickCurrencyCodeDialog(context, initialCode: current);
    if (picked == null || !mounted) return;
    // Let the dialog route finish tearing down before provider work (avoids InheritedWidget dispose races).
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 32));
    if (!mounted) return;
    await ref.read(userProfileProvider.notifier).ensureProfile(currencyCode: picked);
  }

  Future<void> _submit() async {
    if (_amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose a positive income amount')));
      return;
    }
    await ref.read(userProfileProvider.notifier).ensureProfile(
          incomeAmount: _amount,
          incomeFrequency: IncomeFrequency.monthly,
        );
    if (!mounted) return;
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 32));
    if (!mounted) return;
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final code = _currencyCode();
    final sym = _symbolFor(code);

    return OnboardingFormShell(
      step: 2,
      total: 4,
      title: 'What\'s your monthly income?',
      sub: 'We use this to calculate what\'s safe to spend.',
      ctaLabel: 'Continue',
      onCta: _submit,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Text(
                  'MONTHLY INCOME',
                  style: AppText.chip.copyWith(fontSize: 11, letterSpacing: 1.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _editAmountDialog,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(sym, style: AppText.h1.copyWith(fontSize: 22, color: AppColors.primaryLight)),
                      Text(_wholePart(), style: AppText.hero.copyWith(fontSize: 48)),
                      Text(_decimalPart(), style: AppText.h1.copyWith(fontSize: 22, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedPill = i;
                            _amount = _quick[i];
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedPill == i
                                  ? AppColors.primary.withValues(alpha: 0.25)
                                  : Colors.white.withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(100),
                              border: _selectedPill == i ? Border.all(color: AppColors.primary) : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _pillLabel(_quick[i]),
                              style: AppText.body.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _selectedPill == i ? AppColors.primaryLight : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: _pickCurrency,
              child: Text('Currency: $code', style: AppText.label.copyWith(color: AppColors.primaryLight)),
            ),
          ),
        ],
      ),
    );
  }
}
