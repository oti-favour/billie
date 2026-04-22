import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _Shell extends StatelessWidget {
  final Widget body;
  final Widget footer;
  final bool glow;
  const _Shell({required this.body, required this.footer, this.glow = true});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        if (glow)
          Positioned(
            top: -80, left: 0, right: 0,
            child: Center(child: Container(
              width: 380, height: 380,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0x737C3AED), Color(0x147C3AED), Colors.transparent], stops: [0, 0.4, 0.7]),
              ),
            )),
          ),
        SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(children: [
            Expanded(child: body),
            footer,
          ]),
        )),
      ]),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _Shell(
      body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 96, height: 96,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 50, offset: const Offset(0, 20))],
            ),
            child: const Icon(LucideIcons.wallet, size: 44, color: Colors.white),
          ),
          Positioned(top: -4, right: -4, child: Container(
            width: 28, height: 28,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.success),
            child: const Icon(LucideIcons.sparkles, size: 13, color: Colors.white),
          )),
        ]),
        const SizedBox(height: 32),
        Text('Billr', style: AppText.h1.copyWith(fontSize: 36)),
        const SizedBox(height: 8),
        SizedBox(width: 240, child: Text('Track every bill. Know exactly what\'s left to spend.',
          textAlign: TextAlign.center, style: AppText.label.copyWith(fontSize: 13, height: 1.5))),
      ])),
      footer: Column(children: [
        const PillButton(label: 'Get started'),
        const SizedBox(height: 12),
        Text.rich(TextSpan(style: AppText.caption.copyWith(fontSize: 12), children: [
          const TextSpan(text: 'Already have an account? '),
          TextSpan(text: 'Sign in', style: AppText.body.copyWith(color: AppColors.primaryLight, fontSize: 12, fontWeight: FontWeight.w700)),
        ])),
      ]),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final int index;
  const _Feature({required this.icon, required this.title, required this.body, required this.index});

  @override
  Widget build(BuildContext context) {
    return _Shell(
      body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 112, height: 112,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: AppColors.primaryLight.withOpacity(0.25)),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 80, height: 80,
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(20)),
            child: Icon(icon, size: 34, color: Colors.white),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(width: 260, child: Text(title, textAlign: TextAlign.center, style: AppText.h1.copyWith(fontSize: 24))),
        const SizedBox(height: 10),
        SizedBox(width: 260, child: Text(body, textAlign: TextAlign.center, style: AppText.label.copyWith(fontSize: 13, height: 1.6))),
      ])),
      footer: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: i == index ? 20 : 6, height: 6,
          decoration: BoxDecoration(color: i == index ? AppColors.primary : AppColors.cardElevated, borderRadius: BorderRadius.circular(100)),
        ))),
        const SizedBox(height: 20),
        const Row(children: [
          Expanded(child: PillButton(label: 'Skip', primary: false)),
          SizedBox(width: 12),
          Expanded(child: PillButton(label: 'Next')),
        ]),
      ]),
    );
  }
}

class Tour1 extends StatelessWidget { const Tour1({super.key}); @override Widget build(BuildContext c) =>
  const _Feature(icon: LucideIcons.wallet, index: 0, title: 'All your bills in one place',
    body: 'Add rent, subscriptions and utilities — Billr groups them by category automatically.'); }
class Tour2 extends StatelessWidget { const Tour2({super.key}); @override Widget build(BuildContext c) =>
  const _Feature(icon: LucideIcons.bell, index: 1, title: 'Never miss a due date',
    body: 'Smart reminders nudge you days before bills are due, so you\'re always on time.'); }
class Tour3 extends StatelessWidget { const Tour3({super.key}); @override Widget build(BuildContext c) =>
  const _Feature(icon: LucideIcons.trendingUp, index: 2, title: 'Know what\'s left to spend',
    body: 'See your safe-to-spend balance and where your money actually goes each month.'); }

class _FormShell extends StatelessWidget {
  final int step;
  final int total;
  final String title;
  final String sub;
  final Widget child;
  final String cta;
  const _FormShell({required this.step, required this.total, required this.title, required this.sub, required this.child, this.cta = 'Continue'});

  @override
  Widget build(BuildContext context) {
    return _Shell(
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 8),
        Text('STEP $step OF $total', style: AppText.kicker),
        const SizedBox(height: 6),
        Text(title, style: AppText.h1.copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text(sub, style: AppText.label.copyWith(fontSize: 13)),
        const SizedBox(height: 32),
        Expanded(child: child),
      ]),
      footer: PillButton(label: cta),
    );
  }
}

class NameScreen extends StatelessWidget {
  const NameScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _FormShell(
      step: 1, total: 4, title: 'What should we call you?', sub: 'Your name personalizes your Billr dashboard.',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primaryLight.withOpacity(0.25))),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
            child: const Icon(LucideIcons.user, size: 16, color: AppColors.primaryLight),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('YOUR NAME', style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary)),
            const SizedBox(height: 2),
            Text('Alex Morgan', style: AppText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
          ])),
        ]),
      ),
    );
  }
}

class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _FormShell(
      step: 2, total: 4, title: 'What\'s your monthly income?', sub: 'We use this to calculate what\'s safe to spend.',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.primaryLight.withOpacity(0.2))),
        child: Column(children: [
          Text('MONTHLY INCOME', style: AppText.chip.copyWith(fontSize: 11, letterSpacing: 1.5, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('\$', style: AppText.h1.copyWith(fontSize: 22, color: AppColors.primaryLight)),
            Text('4,550', style: AppText.hero.copyWith(fontSize: 48)),
            Text('.00', style: AppText.h1.copyWith(fontSize: 22, color: AppColors.textSecondary)),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: i == 1 ? AppColors.primary.withOpacity(0.25) : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(100),
                  border: i == 1 ? Border.all(color: AppColors.primary) : null,
                ),
                alignment: Alignment.center,
                child: Text(['\$3,000', '\$4,500', '\$6,000'][i], style: AppText.body.copyWith(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: i == 1 ? AppColors.primaryLight : AppColors.textSecondary,
                )),
              )),
            ],
          ]),
        ]),
      ),
    );
  }
}

class AddBillScreen extends StatelessWidget {
  const AddBillScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final cats = [
      (LucideIcons.zap, 'Utilities', AppColors.warning, true),
      (LucideIcons.home, 'Housing', AppColors.success, false),
      (LucideIcons.bell, 'Subs', AppColors.primaryLight, false),
      (LucideIcons.dollarSign, 'Other', AppColors.primary, false),
    ];
    return _FormShell(
      step: 3, total: 4, title: 'Add your first bill', sub: 'Start with something recurring — you can edit or add more anytime.',
      cta: 'Add bill',
      child: Column(children: [
        _field('BILL NAME', 'Electricity'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AMOUNT', style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('\$', style: AppText.title.copyWith(fontSize: 14, color: AppColors.primaryLight, fontWeight: FontWeight.w700)),
              Text('84.20', style: AppText.h1.copyWith(fontSize: 26)),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Align(alignment: Alignment.centerLeft, child: Text('CATEGORY', style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary))),
        const SizedBox(height: 8),
        Row(children: [
          for (var i = 0; i < cats.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: cats[i].$4 ? AppColors.primary.withOpacity(0.18) : AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: cats[i].$4 ? Border.all(color: AppColors.primary) : null,
              ),
              child: Column(children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: cats[i].$3.withOpacity(0.13), borderRadius: BorderRadius.circular(12)),
                  child: Icon(cats[i].$1, size: 14, color: cats[i].$3),
                ),
                const SizedBox(height: 6),
                Text(cats[i].$2, style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0, color: cats[i].$4 ? Colors.white : AppColors.textSecondary)),
              ]),
            )),
          ],
        ]),
      ]),
    );
  }

  Widget _field(String label, String value) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppText.chip.copyWith(fontSize: 10, letterSpacing: 0.5, color: AppColors.textSecondary)),
      const SizedBox(height: 4),
      Text(value, style: AppText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
    ]),
  );
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final rows = [('2 days before due', true), ('Day of due date', true), ('Overdue alert', false)];
    return _FormShell(
      step: 4, total: 4, title: 'Enable notifications?', sub: 'We\'ll remind you 2 days before bills are due — never miss one again.',
      cta: 'Enable notifications',
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(28), border: Border.all(color: AppColors.primaryLight.withOpacity(0.2))),
        child: Column(children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24)),
              child: const Icon(LucideIcons.bellRing, size: 32, color: Colors.white),
            ),
            Positioned(top: -4, right: -4, child: Container(
              width: 20, height: 20,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.danger, border: Border.all(color: AppColors.card, width: 2)),
            )),
          ]),
          const SizedBox(height: 16),
          Text('Smart reminders', style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Get a gentle ping before due dates. No spam, ever.', textAlign: TextAlign.center, style: AppText.label.copyWith(fontSize: 12, height: 1.5)),
          const SizedBox(height: 20),
          ...rows.map((r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              Icon(LucideIcons.check, size: 14, color: r.$2 ? AppColors.success : AppColors.textMuted),
              const SizedBox(width: 12),
              Expanded(child: Text(r.$1, style: AppText.body.copyWith(fontSize: 12, color: r.$2 ? Colors.white : AppColors.textMuted))),
              Container(
                width: 32, height: 20,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: r.$2 ? AppColors.primary : AppColors.cardElevated, borderRadius: BorderRadius.circular(100)),
                child: Align(
                  alignment: r.$2 ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(width: 16, height: 16, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white)),
                ),
              ),
            ]),
          )),
        ]),
      ),
    );
  }
}

class AllSetScreen extends StatelessWidget {
  const AllSetScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _Shell(
      body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 112, height: 112,
          decoration: BoxDecoration(
            shape: BoxShape.circle, gradient: AppColors.successGradient,
            boxShadow: [BoxShadow(color: AppColors.success.withOpacity(0.45), blurRadius: 50, offset: const Offset(0, 20))],
          ),
          child: const Icon(LucideIcons.check, size: 52, color: Colors.white),
        ),
        const SizedBox(height: 32),
        Text("You're all set!", style: AppText.h1.copyWith(fontSize: 28)),
        const SizedBox(height: 10),
        SizedBox(width: 260, child: Text("Welcome to Billr, Alex. Your dashboard is ready — let's take control of your bills.",
          textAlign: TextAlign.center, style: AppText.label.copyWith(fontSize: 13, height: 1.6))),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: AppColors.success.withOpacity(0.14), borderRadius: BorderRadius.circular(100)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(LucideIcons.sparkles, size: 13, color: AppColors.success),
            const SizedBox(width: 8),
            Text('7-day Pro trial unlocked', style: AppText.chip.copyWith(fontSize: 11, color: AppColors.success, letterSpacing: 0)),
          ]),
        ),
      ])),
      footer: const PillButton(label: 'Open dashboard'),
    );
  }
}
