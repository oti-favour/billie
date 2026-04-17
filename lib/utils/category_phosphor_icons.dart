import 'package:flutter/widgets.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Maps persisted category `iconKey` strings to Phosphor icons (premium weight + consistency).
IconData categoryPhosphorIcon(String iconKey) {
  return switch (iconKey) {
    'bolt' => PhosphorIconsRegular.lightning,
    'shopping_cart' => PhosphorIconsRegular.shoppingCart,
    'local_gas_station' => PhosphorIconsRegular.gasPump,
    'home' => PhosphorIconsRegular.house,
    'directions_bus' => PhosphorIconsRegular.bus,
    'favorite' => PhosphorIconsRegular.heart,
    'subscriptions' => PhosphorIconsRegular.repeat,
    'build' => PhosphorIconsRegular.wrench,
    'category' => PhosphorIconsRegular.squaresFour,
    'label' => PhosphorIconsRegular.tag,
    _ => PhosphorIconsRegular.tag,
  };
}
