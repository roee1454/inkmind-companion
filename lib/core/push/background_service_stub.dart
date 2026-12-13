import 'background_service.dart';

BackgroundService createBackgroundService() => const _NoBackgroundService();

class _NoBackgroundService implements BackgroundService {
  const _NoBackgroundService();

  @override
  bool get available => false;

  @override
  Future<void> start({required String apiBaseUrl}) async {}

  @override
  Future<void> stop() async {}

  @override
  void sendAccessToken(String token) {}

  @override
  void beat({required bool onScreen}) {}

  @override
  void onTokenRequested(void Function() handler) {}

  @override
  void onServiceReady(void Function() handler) {}

  @override
  Future<bool> requestUnrestrictedBattery() async => false;
}
