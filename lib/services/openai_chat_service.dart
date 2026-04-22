import 'dart:convert';

import 'package:billtracker/services/openai_api_key.dart';
import 'package:http/http.dart' as http;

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
  Future<String> chatCompletion({
    required List<Map<String, dynamic>> messages,
    String model = kDefaultOpenAiChatModel,
    String? apiKey,
    bool responseJsonObject = true,
  }) async {
    final key = (apiKey ?? kOpenAiApiKeyFromDefine).trim();
    if (key.isEmpty) {
      throw OpenAiChatException(
        'Missing OpenAI API key. Run with --dart-define=OPENAI_API_KEY=sk-... '
        'or --dart-define-from-file=secrets.json (see README).',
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

    final response = await _client
        .post(
          uri,
          headers: {
            'Authorization': 'Bearer $key',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(bodyMap),
        )
        .timeout(const Duration(seconds: 90));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String detail = response.body;
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err['error'] is Map) {
          detail = (err['error'] as Map)['message']?.toString() ?? detail;
        }
      } catch (_) {}
      throw OpenAiChatException(detail.isEmpty ? 'Request failed' : detail, statusCode: response.statusCode);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw OpenAiChatException('Unexpected response shape');
    }
    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw OpenAiChatException('No choices in response');
    }
    final first = choices.first;
    if (first is! Map<String, dynamic>) {
      throw OpenAiChatException('Unexpected choice shape');
    }
    final msg = first['message'];
    if (msg is! Map<String, dynamic>) {
      throw OpenAiChatException('Unexpected message shape');
    }
    final content = msg['content'];
    if (content is! String || content.trim().isEmpty) {
      throw OpenAiChatException('Empty assistant content');
    }
    return content.trim();
  }

  void close() {
    _client.close();
  }
}
