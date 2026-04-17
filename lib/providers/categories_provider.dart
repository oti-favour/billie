import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/providers/billie_store_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All categories (seeded + custom), sorted by name for predictable UI.
final categoriesProvider = StateNotifierProvider<CategoriesNotifier, List<BillCategoryEntry>>((ref) {
  return CategoriesNotifier(ref);
});

class CategoriesNotifier extends StateNotifier<List<BillCategoryEntry>> {
  CategoriesNotifier(this._ref) : super(const []) {
    reloadFromStore();
  }

  final Ref _ref;

  /// Call after Hive wipe or external category edits.
  void reloadFromStore() {
    final list = _ref.read(billieLocalStoreProvider).loadCategories();
    list.sort((a, b) => a.name.compareTo(b.name));
    state = list;
  }

  Future<void> addCustom(BillCategoryEntry entry) async {
    await _ref.read(billieLocalStoreProvider).saveCategory(entry);
    reloadFromStore();
  }

  Future<void> removeCustom(String id) async {
    await _ref.read(billieLocalStoreProvider).deleteCategory(id);
    reloadFromStore();
  }

  BillCategoryEntry? byId(String id) {
    for (final c in state) {
      if (c.id == id) return c;
    }
    return null;
  }
}
