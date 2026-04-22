import 'package:billtracker/app.dart';
import 'package:billtracker/providers/ask_billie_chat_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/services/hive_bootstrap.dart';
import 'package:billtracker/services/notification_service.dart';
import 'package:billtracker/services/openai_api_key_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Entry point: Flutter bindings + Hive + notification init before `runApp`.
///
/// Notification **permission** is requested later on onboarding (value-first), not here.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initBillieHive();

  final notifications = NotificationService();
  await notifications.init();

  final openAiApiKey = await loadOpenAiApiKey();
  debugPrint('[AskBillie] Startup: OpenAI key cached (non-empty=${openAiApiKey.trim().isNotEmpty})');

  runApp(
    ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(notifications),
        openAiApiKeyCachedProvider.overrideWithValue(openAiApiKey),
      ],
      child: const BillTrackerApp(),
    ),
  );
}
