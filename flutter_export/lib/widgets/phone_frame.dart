import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';

/// Demo-only phone frame for a gallery preview.
/// Remove this widget when shipping the real app.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  final String? label;
  const PhoneFrame({super.key, required this.child, this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 360, height: 760,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(52),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 80, offset: const Offset(0, 40))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(46),
            child: Container(
              color: AppColors.background,
              child: Stack(children: [
                Positioned.fill(child: Padding(padding: const EdgeInsets.only(top: 44), child: child)),
                // status bar
                Positioned(top: 0, left: 0, right: 0, height: 44,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('9:41', style: AppText.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                        const Row(children: [
                          Icon(LucideIcons.signal, size: 14, color: Colors.white),
                          SizedBox(width: 6),
                          Icon(LucideIcons.wifi, size: 14, color: Colors.white),
                          SizedBox(width: 6),
                          Icon(LucideIcons.batteryFull, size: 16, color: Colors.white),
                        ]),
                      ],
                    ),
                  ),
                ),
                // notch
                Positioned(top: 10, left: 0, right: 0, child: Center(
                  child: Container(width: 110, height: 26, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(100))),
                )),
              ]),
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 12),
          Text(label!, style: AppText.kicker.copyWith(fontSize: 13, letterSpacing: 0.5)),
        ],
      ],
    );
  }
}
