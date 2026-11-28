/// Build-time settings. Override with `--dart-define=API_BASE_URL=https://api.example.com`.
class AppConfig {
  const AppConfig({required this.apiBaseUrl});

  /// The server origin; the generated client adds the `/v1/...` paths.
  final String apiBaseUrl;

  static const fromEnvironment = AppConfig(
    apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000'),
  );
}
