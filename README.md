# Billie (billtracker)

Local-first bill tracker built with Flutter, Riverpod, and Hive.

## Ask Billie (AI chat)

The home screen includes a sparkle button that opens **Ask Billie**, an assistant that calls the [OpenAI Chat Completions API](https://platform.openai.com/docs/api-reference/chat) using your bills and profile as context.

**API key (required for real replies):** do not commit secrets. Pick one approach:

1. **Dart define** (works for `flutter run` and `flutter build`):

   ```bash
   flutter run --dart-define=OPENAI_API_KEY=sk-your-key-here
   ```

2. **Define-from-file** (Flutter 3.7+): create a JSON file (e.g. `secrets.json`) in the project root, add it to `.gitignore` (already listed), then:

   ```json
   {"OPENAI_API_KEY": "sk-your-key-here"}
   ```

   ```bash
   flutter run --dart-define-from-file=secrets.json
   ```

3. **Flutter asset** (optional): `secrets.json` is listed under `flutter.assets` in `pubspec.yaml` so the app can load a key at runtime from the asset bundle. Copy `secrets.json.example` to `secrets.json` in the project root and paste your key (the real file stays gitignored if you prefer). A `flutter pub get` / build requires that file to exist on disk when the asset is declared.

The default model is `gpt-4o-mini` (see `lib/services/openai_chat_service.dart`). The assistant answers from your local data only; it does not add or edit bills automatically.

## Getting started

```bash
flutter pub get
flutter run
```

For more on Flutter development, see the [Flutter documentation](https://docs.flutter.dev/).
