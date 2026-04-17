import 'package:hive/hive.dart';

/// One row in the category catalog (built-in seeds + user-created customs).
class BillCategoryEntry {
  BillCategoryEntry({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.isCustom,
  });

  final String id;
  final String name;

  /// Maps to [categoryIcon] below — keeps Hive storage string-only.
  final String iconKey;
  final bool isCustom;

  BillCategoryEntry copyWith({String? name, String? iconKey}) {
    return BillCategoryEntry(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      isCustom: isCustom,
    );
  }
}

/// Hive adapter for [BillCategoryEntry] (typeId 2).
class BillCategoryEntryAdapter extends TypeAdapter<BillCategoryEntry> {
  @override
  final int typeId = 2;

  @override
  BillCategoryEntry read(BinaryReader reader) {
    return BillCategoryEntry(
      id: reader.readString(),
      name: reader.readString(),
      iconKey: reader.readString(),
      isCustom: reader.readBool(),
    );
  }

  @override
  void write(BinaryWriter writer, BillCategoryEntry obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.iconKey);
    writer.writeBool(obj.isCustom);
  }
}

/// Stable ids for seeded categories (referenced by bills and migrations).
abstract final class DefaultCategoryIds {
  static const utilities = 'cat_utilities';
  static const groceries = 'cat_groceries';
  static const fuel = 'cat_fuel';
  static const rent = 'cat_rent';
  static const transport = 'cat_transport';
  static const health = 'cat_health';
  static const subscriptions = 'cat_subscriptions';
  static const maintenance = 'cat_maintenance';
  static const other = 'cat_other';
}

/// Default catalog rows inserted once when the categories box is empty.
List<BillCategoryEntry> defaultCategorySeeds() => [
      BillCategoryEntry(id: DefaultCategoryIds.utilities, name: 'Utilities', iconKey: 'bolt', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.groceries, name: 'Groceries', iconKey: 'shopping_cart', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.fuel, name: 'Fuel', iconKey: 'local_gas_station', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.rent, name: 'Rent', iconKey: 'home', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.transport, name: 'Transport', iconKey: 'directions_bus', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.health, name: 'Health', iconKey: 'favorite', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.subscriptions, name: 'Subscriptions', iconKey: 'subscriptions', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.maintenance, name: 'Maintenance', iconKey: 'build', isCustom: false),
      BillCategoryEntry(id: DefaultCategoryIds.other, name: 'Other', iconKey: 'category', isCustom: false),
    ];
