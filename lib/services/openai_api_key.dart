/// OpenAI API key from compile-time `--dart-define=OPENAI_API_KEY=...`
/// or `--dart-define-from-file=secrets.json` (JSON map with string values).
const String kOpenAiApiKeyFromDefine = String.fromEnvironment('OPENAI_API_KEY', defaultValue: '');

bool get hasOpenAiApiKeyFromDefine => kOpenAiApiKeyFromDefine.trim().isNotEmpty;
