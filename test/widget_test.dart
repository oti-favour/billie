import 'dart:io';

import 'package:billtracker/app.dart';
import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/services/hive_bootstrap.dart';
import 'package:billtracker/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('billie_widget_');
    await initBillieHiveForTest(tempDir.path);
    await Hive.box<AppPrefs>(HiveBoxes.app).put('prefs', const AppPrefs(onboardingCompleted: true));
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('App boots into main shell with Home tab (Billr nav)', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationServiceProvider.overrideWithValue(NotificationService()),
        ],
        child: const BillTrackerApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Home'), findsWidgets);
    expect(find.text('LEFT AFTER BILLS'), findsOneWidget);
  });
}
