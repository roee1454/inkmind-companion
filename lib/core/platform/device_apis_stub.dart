import 'device_apis.dart';

DeviceApis createDeviceApis() => const _NoDeviceApis();

/// Outside the browser these features come from other plugins or are not needed.
class _NoDeviceApis implements DeviceApis {
  const _NoDeviceApis();

  @override
  Future<void> setBadge(int count) async {}

  @override
  bool get canKeepAwake => false;

  @override
  Future<void> keepAwake(bool on) async {}

  @override
  bool get canShare => false;

  @override
  Future<bool> share({required String text, String? title}) async => false;

  @override
  bool get canPickContact => false;

  @override
  Future<PickedContact?> pickContact() async => null;
}
