import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/models/user_profile.dart';
import 'package:hive_flutter/hive_flutter.dart';

const _appPrefsKey = 'prefs';

/// Hive box names — single source of truth so tests and prod stay aligned.
abstract final class HiveBoxes {
  static const app = 'billie_app';
  static const user = 'billie_user';
  static const bills = 'billie_bills';
  static const categories = 'billie_categories';
  /// String keys → dynamic values; stores read ids for derived in-app notifications.
  static const inAppNotifReads = 'billie_inapp_notif_reads';
}

void _registerAdapters() {
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserProfileAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(AppPrefsAdapter());
  if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BillCategoryEntryAdapter());
  if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(BillAdapter());
}

/// Opens boxes after [Hive.initFlutter] or [Hive.init] (tests).
Future<void> openBillieBoxes() async {
  _registerAdapters();

  await Hive.openBox<AppPrefs>(HiveBoxes.app);
  await Hive.openBox<UserProfile>(HiveBoxes.user);
  await Hive.openBox<Bill>(HiveBoxes.bills);
  await Hive.openBox<BillCategoryEntry>(HiveBoxes.categories);
  await Hive.openBox(HiveBoxes.inAppNotifReads);

  await _seedCategoriesIfEmpty();

  final appBox = Hive.box<AppPrefs>(HiveBoxes.app);
  if (appBox.get(_appPrefsKey) == null) {
    await appBox.put(_appPrefsKey, const AppPrefs());
  }
}

/// Registers adapters, opens boxes, seeds categories once.
///
/// Called from [main] before [runApp] so Riverpod notifiers can read synchronously.
Future<void> initBillieHive() async {
  await Hive.initFlutter();
  await openBillieBoxes();
}

/// Test harness: [path] should be an empty temp directory unique per test file.
Future<void> initBillieHiveForTest(String path) async {
  Hive.init(path);
  await openBillieBoxes();
}

Future<void> _seedCategoriesIfEmpty() async {
  final box = Hive.box<BillCategoryEntry>(HiveBoxes.categories);
  if (box.isEmpty) {
    for (final c in defaultCategorySeeds()) {
      await box.put(c.id, c);
    }
  }
}

/// Clears all Billie Hive data (used by Settings “clear all”).
Future<void> wipeBillieHive() async {
  await Hive.box<AppPrefs>(HiveBoxes.app).clear();
  await Hive.box<UserProfile>(HiveBoxes.user).clear();
  await Hive.box<Bill>(HiveBoxes.bills).clear();
  await Hive.box<BillCategoryEntry>(HiveBoxes.categories).clear();
  await Hive.box(HiveBoxes.inAppNotifReads).clear();
  await _seedCategoriesIfEmpty();
  await Hive.box<AppPrefs>(HiveBoxes.app).put(_appPrefsKey, const AppPrefs(onboardingCompleted: false));
}
