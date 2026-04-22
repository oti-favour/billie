import 'package:flutter/widgets.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Lucide icons for Billr `BillRow` / dashboard rows (matches category `iconKey` from Hive).
IconData categoryLucideIcon(String iconKey) {
  return switch (iconKey) {
    'bolt' => LucideIcons.zap,
    'shopping_cart' => LucideIcons.shoppingCart,
    'local_gas_station' => LucideIcons.fuel,
    'home' => LucideIcons.home,
    'directions_bus' => LucideIcons.bus,
    'favorite' => LucideIcons.heart,
    'subscriptions' => LucideIcons.repeat,
    'build' => LucideIcons.wrench,
    'category' => LucideIcons.layoutGrid,
    'label' => LucideIcons.tag,
    _ => LucideIcons.tag,
  };
}
