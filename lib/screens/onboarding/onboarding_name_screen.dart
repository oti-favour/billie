import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Captures a friendly first name used in dashboard greetings.
class OnboardingNameScreen extends ConsumerStatefulWidget {
  const OnboardingNameScreen({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  ConsumerState<OnboardingNameScreen> createState() => _OnboardingNameScreenState();
}

class _OnboardingNameScreenState extends ConsumerState<OnboardingNameScreen> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final n = _name.text.trim();
    if (n.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your first name')));
      return;
    }
    await ref.read(userProfileProvider.notifier).ensureProfile(firstName: n);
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
          Text('Hey, what should we call you?', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'First name is perfect — we’ll use it to cheer you on in the app.',
            style: t.bodyMedium?.copyWith(color: Colors.white60),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'First name'),
            onSubmitted: (_) => _submit(),
          ),
          const Spacer(),
          FilledButton(onPressed: _submit, child: const Text('Next')),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
