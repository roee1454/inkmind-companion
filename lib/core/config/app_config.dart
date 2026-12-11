/// Build-time settings. Override with `--dart-define=API_BASE_URL=https://api.example.com`.
class AppConfig {
  const AppConfig({required this.apiBaseUrl, this.useMockApi = false});

  /// The server origin; the generated client adds the `/v1/...` paths.
  final String apiBaseUrl;

  /// Offline mode: no server is contacted, canned in-memory responses are used. `--dart-define=MOCK_API=true`.
  final bool useMockApi;

  static const fromEnvironment = AppConfig(
    apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:3000'),
    useMockApi: bool.fromEnvironment('MOCK_API'),
  );
}
