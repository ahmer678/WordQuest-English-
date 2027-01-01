/// AI speaking practice configuration placeholder.
///
/// No API key is embedded in the app. When the AI provider account is
/// funded, the key must NOT be shipped inside the app binary; calls
/// should go through a small server that holds the key. Until then
/// this stays unconfigured and the UI shows "coming soon".
/// A build-time value can be passed for internal testing only:
///   flutter build appbundle --dart-define=PARLUMA_AI_API_KEY=...
class AiConfig {
  static const String apiKey =
      String.fromEnvironment('PARLUMA_AI_API_KEY', defaultValue: '');

  static bool get isConfigured => apiKey.isNotEmpty;
}
