import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Currency selection: drives every money label via `intl` + ISO codes.
class OnboardingCurrencyScreen extends ConsumerStatefulWidget {
  const OnboardingCurrencyScreen({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  ConsumerState<OnboardingCurrencyScreen> createState() => _OnboardingCurrencyScreenState();
}

class _OnboardingCurrencyScreenState extends ConsumerState<OnboardingCurrencyScreen> {
  String? _code;

  @override
  Widget build(BuildContext context) {
    _code ??= ref.watch(userProfileProvider)?.currencyCode ?? defaultCurrencyCodeFromPlatform();
    final code = _code!;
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
          Text('Which currency should we use?', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('You can change this anytime in Settings.', style: t.bodyMedium?.copyWith(color: Colors.white60)),
          const SizedBox(height: 24),
          DropdownButtonFormField<String>(
            value: code,
            decoration: const InputDecoration(labelText: 'Currency'),
            items: commonCurrencyCodes
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _code = v ?? code),
          ),
          const Spacer(),
          FilledButton(
            onPressed: () async {
              await ref.read(userProfileProvider.notifier).ensureProfile(currencyCode: code);
              widget.onContinue();
            },
            child: const Text('Next'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
