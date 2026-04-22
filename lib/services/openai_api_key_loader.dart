import 'dart:convert';

import 'package:billtracker/services/openai_api_key.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Resolves the OpenAI API key: compile-time [kOpenAiApiKeyFromDefine] first, else [secrets.json] asset.
Future<String> loadOpenAiApiKey() async {
  try {
    final fromDefine = kOpenAiApiKeyFromDefine.trim();
    if (fromDefine.isNotEmpty) {
      debugPrint('[AskBillie] API key: using compile-time OPENAI_API_KEY (length ${fromDefine.length})');
      return fromDefine;
    }

    debugPrint('[AskBillie] API key: compile-time empty; loading secrets.json from asset bundle...');
    try {
      final raw = await rootBundle.loadString('secrets.json');
      debugPrint('[AskBillie] secrets.json asset read ok, char length ${raw.length}');
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        debugPrint('[AskBillie] secrets.json: root is not a JSON object');
        return '';
      }
      final k = (decoded['OPENAI_API_KEY'] as String?)?.trim() ?? '';
      debugPrint('[AskBillie] API key from secrets.json length ${k.length}');
      return k;
    } catch (e, st) {
      debugPrint('[AskBillie] Asset secrets.json load/parse failed: $e\n$st');
      return '';
    }
  } catch (e, st) {
    debugPrint('[AskBillie] loadOpenAiApiKey unexpected: $e\n$st');
    return '';
  }
}
