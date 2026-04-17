import 'package:flutter/material.dart';

/// Maps persisted `BillCategoryEntry.iconKey` to Material icons for list tiles.
IconData categoryIcon(String iconKey) {
  return switch (iconKey) {
    'bolt' => Icons.bolt_outlined,
    'shopping_cart' => Icons.shopping_cart_outlined,
    'local_gas_station' => Icons.local_gas_station_outlined,
    'home' => Icons.home_outlined,
    'directions_bus' => Icons.directions_bus_outlined,
    'favorite' => Icons.favorite_outline,
    'subscriptions' => Icons.subscriptions_outlined,
    'build' => Icons.build_outlined,
    'category' => Icons.category_outlined,
    _ => Icons.label_outline,
  };
}
