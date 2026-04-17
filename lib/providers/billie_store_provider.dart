import 'package:billtracker/repositories/billie_local_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Single Hive-backed store instance for the whole app process.
final billieLocalStoreProvider = Provider<BillieLocalStore>((ref) => BillieLocalStore());
