import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Top-level for [compute] — request bodies can be large (full bill context).
String openAiEncodeRequestJson(Map<String, dynamic> body) => jsonEncode(body);

/// Top-level for [compute] — decode + walk OpenAI chat completion JSON on a worker isolate.
String openAiExtractAssistantMessageContent(String responseBody) {
  final decoded = jsonDecode(responseBody);
  if (decoded is! Map<String, dynamic>) {
    throw FormatException('Unexpected response shape (not a JSON object)');
  }
  final choices = decoded['choices'];
  if (choices is! List || choices.isEmpty) {
    throw FormatException('No choices in response');
  }
  final first = choices.first;
  if (first is! Map<String, dynamic>) {
    throw FormatException('Unexpected choice shape');
  }
  final msg = first['message'];
  if (msg is! Map<String, dynamic>) {
    throw FormatException('Unexpected message shape');
  }
  final content = msg['content'];
  if (content is! String || content.trim().isEmpty) {
    throw FormatException('Empty assistant content');
  }
  return content.trim();
}

/// Default model: fast and inexpensive for in-app Q&A.
const String kDefaultOpenAiChatModel = 'gpt-4o-mini';

/// Chat Completions API (same path the app has always used).
const String kOpenAiChatCompletionsUrl = 'https://api.openai.com/v1/chat/completions';

class OpenAiChatException implements Exception {
  OpenAiChatException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => 'OpenAiChatException($statusCode): $message';
}

class OpenAiChatService {
  OpenAiChatService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Non-streaming completion; expects JSON in the assistant message ([response_format]).
  /// [apiKey] must be non-empty (resolve with [loadOpenAiApiKey] before calling).
  Future<String> chatCompletion({
    required List<Map<String, dynamic>> messages,
    required String apiKey,
    String model = kDefaultOpenAiChatModel,
    bool responseJsonObject = true,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      throw OpenAiChatException(
        'Missing OpenAI API key. Use --dart-define=OPENAI_API_KEY=..., '
        '--dart-define-from-file=secrets.json, or add secrets.json as a Flutter asset (see README).',
      );
    }

    final uri = Uri.parse(kOpenAiChatCompletionsUrl);
    final bodyMap = <String, dynamic>{
      'model': model,
      'messages': messages,
      'temperature': 0.35,
    };
    if (responseJsonObject) {
      bodyMap['response_format'] = {'type': 'json_object'};
    }

    debugPrint('[AskBillie] HTTP POST $kOpenAiChatCompletionsUrl (model=$model, timeout=${timeout.inSeconds}s)');

    final bodyStr = await compute(openAiEncodeRequestJson, bodyMap);

    late http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {
              'Authorization': 'Bearer $key',
              'Content-Type': 'application/json',
            },
            body: bodyStr,
          )
          .timeout(timeout);
    } on TimeoutException catch (e, st) {
      debugPrint('[AskBillie] API request timed out: $e\n$st');
      throw OpenAiChatException('Request timed out after ${timeout.inSeconds} seconds');
    } catch (e, st) {
      debugPrint('[AskBillie] API request failed: $e\n$st');
      rethrow;
    }

    debugPrint('[AskBillie] API response status ${response.statusCode}, body length ${response.body.length}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = response.body;
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err['error'] is Map) {
          detail = (err['error'] as Map)['message']?.toString() ?? detail;
        }
      } catch (e) {
        debugPrint('[AskBillie] Could not parse error JSON: $e');
      }
      throw OpenAiChatException(detail.isEmpty ? 'Request failed' : detail, statusCode: response.statusCode);
    }

    try {
      return await compute(openAiExtractAssistantMessageContent, response.body);
    } catch (e, st) {
      if (e is OpenAiChatException) rethrow;
      debugPrint('[AskBillie] JSON parse of API response failed: $e\n$st');
      throw OpenAiChatException('Invalid API response: $e');
    }
  }

  void close() {
    _client.close();
  }
}
