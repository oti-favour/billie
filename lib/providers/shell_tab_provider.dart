import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Drives which root tab [MainShell] shows so the dashboard gear can jump to Settings without nested navigators.
final shellTabIndexProvider = StateProvider<int>((ref) => 0);
