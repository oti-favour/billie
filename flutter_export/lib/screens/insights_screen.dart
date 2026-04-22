import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../widgets/bottom_nav.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bars = [
      ('Jan', 70, 45, 25, false),
      ('Feb', 72, 50, 22, false),
      ('Mar', 85, 55, 30, false),
      ('Apr', 92, 48, 44, true),
      ('May', 60, 38, 22, false),
      ('Jun', 78, 52, 26, false),
    ];

    final cats = [
      ('Housing', 58, AppColors.primary),
      ('Utilities', 18, AppColors.primaryLight),
      ('Subscriptions', 14, AppColors.success),
      ('Other', 10, AppColors.warning),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        ListView(padding: const EdgeInsets.only(bottom: 120), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Insights', style: AppText.h1.copyWith(fontSize: 26)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(100)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  _navArrow(LucideIcons.chevronLeft),
                  Column(children: [
                    Text('April 2026', style: AppText.body.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text('Current month', style: AppText.caption.copyWith(fontSize: 10)),
                  ]),
                  _navArrow(LucideIcons.chevronRight),
                ]),
              ),
            ]),
          ),

          // Bar chart
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('CASH FLOW', style: AppText.kicker.copyWith(fontSize: 11, color: AppColors.textSecondary, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('\$', style: AppText.body.copyWith(fontSize: 12, fontWeight: FontWeight.w700)),
                      Text('4,550', style: AppText.h1.copyWith(fontSize: 28)),
                    ]),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    _legend(AppColors.primaryLight, 'Income'),
                    const SizedBox(height: 6),
                    _legend(AppColors.danger, 'Expense'),
                    const SizedBox(height: 6),
                    _legend(AppColors.success, 'Left'),
                  ]),
                ]),
                const SizedBox(height: 20),
                SizedBox(
                  height: 140,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: bars.map((b) => Expanded(
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        SizedBox(
                          height: 110,
                          child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
                            _bar(b.$2.toDouble(), AppColors.primaryLight, b.$5),
                            const SizedBox(width: 3),
                            _bar(b.$3.toDouble(), AppColors.danger, b.$5),
                            const SizedBox(width: 3),
                            _bar(b.$4.toDouble(), AppColors.success, b.$5),
                          ]),
                        ),
                        const SizedBox(height: 8),
                        Text(b.$1, style: AppText.caption.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: b.$5 ? AppColors.primaryLight : AppColors.textMuted)),
                      ]),
                    )).toList(),
                  ),
                ),
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // Donut
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('CATEGORY BREAKDOWN', style: AppText.kicker.copyWith(fontSize: 11, color: AppColors.textSecondary, letterSpacing: 1)),
                const SizedBox(height: 16),
                Row(children: [
                  SizedBox(
                    width: 150, height: 150,
                    child: Stack(alignment: Alignment.center, children: [
                      CustomPaint(size: const Size(150, 150), painter: _DonutPainter(cats)),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('Total', style: AppText.caption.copyWith(fontSize: 10)),
                        Text('\$1,702', style: AppText.title.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
                      ]),
                    ]),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Column(children: cats.map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: c.$3)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(c.$1, style: AppText.body.copyWith(fontSize: 12))),
                      Text('${c.$2}%', style: AppText.body.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                    ]),
                  )).toList())),
                ]),
              ]),
            ),
          ),
        ]),
        const Align(alignment: Alignment.bottomCenter, child: BottomNav(active: 'insights')),
      ]),
    );
  }

  Widget _navArrow(IconData icon) => Container(
    width: 32, height: 32,
    decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.1), shape: BoxShape.circle),
    child: Icon(icon, size: 16, color: AppColors.primaryLight),
  );

  Widget _legend(Color c, String l) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: c)),
    const SizedBox(width: 6),
    Text(l, style: AppText.caption.copyWith(fontSize: 10, fontWeight: FontWeight.w600)),
  ]);

  Widget _bar(double pct, Color color, bool active) => Container(
    width: 7,
    height: pct * 1.1,
    decoration: BoxDecoration(
      color: active ? color : color.withOpacity(0.35),
      borderRadius: BorderRadius.circular(100),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  final List<(String, int, Color)> cats;
  _DonutPainter(this.cats);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 54.0;
    final bg = Paint()..style = PaintingStyle.stroke..strokeWidth = 18..color = AppColors.background;
    canvas.drawCircle(center, radius, bg);

    double start = -pi / 2;
    for (final c in cats) {
      final sweep = (c.$2 / 100) * 2 * pi;
      final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 18..color = c.$3;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
