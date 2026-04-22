import 'package:flutter/material.dart';

/// Premium route: combines fade + slight upward slide instead of the stock Material push.
///
/// Used for bill form pushes so navigation matches the rest of the visual polish.
Route<T> billieFadeSlideRoute<T extends Object?>(Widget page) {
  return PageRouteBuilder<T>(
    opaque: true,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}
