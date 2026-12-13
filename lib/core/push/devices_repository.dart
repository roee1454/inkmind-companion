import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../api/api_providers.dart';

/// The server's list of devices that receive push (Web Push subscriptions).
class DevicesRepository {
  DevicesRepository(this._api);
  final InkmindApi _api;

  DevicesApi get _devices => _api.getDevicesApi();

  /// The public VAPID key a browser subscribes with; null when the server has no Web Push configured.
  Future<String?> vapidKey() async => (await _devices.devicesControllerVapidKey()).data?.publicKey;

  /// Registers or refreshes a subscription (the same endpoint again just updates it).
  Future<void> registerWebPush({required String endpoint, required String p256dh, required String auth, String? userAgent}) async {
    await _devices.devicesControllerRegister(
      registerDeviceDto: RegisterDeviceDto(platform: RegisterDeviceDtoPlatformEnum.webPush, token: endpoint, p256dh: p256dh, auth: auth, userAgent: userAgent),
    );
  }
}

final devicesRepositoryProvider = Provider<DevicesRepository>((ref) => DevicesRepository(ref.watch(apiClientProvider).api));
