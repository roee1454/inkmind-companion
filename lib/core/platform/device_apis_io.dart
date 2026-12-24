import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';

import '../contacts/clean_phone.dart';
import 'device_apis.dart';

DeviceApis createDeviceApis() => defaultTargetPlatform == TargetPlatform.iOS ? const _IosDeviceApis() : const _NoDeviceApis();

/// The other end is `DeviceApis` in `ios/Runner/AppDelegate.swift`.
const _channel = MethodChannel('inkmind/device_apis');

class _IosDeviceApis implements DeviceApis {
  const _IosDeviceApis();

  /// These are extras: when the native side refuses or is missing, the feature does nothing and the app goes on.
  Future<T?> _call<T>(String method, Object? argument) async {
    try {
      return await _channel.invokeMethod<T>(method, argument);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> setBadge(int count) => _call<void>('setBadge', count);

  @override
  bool get canKeepAwake => true;

  @override
  Future<void> keepAwake(bool on) => _call<void>('keepAwake', on);

  @override
  bool get canShare => true;

  @override
  Future<bool> share({required String text, String? title}) async => await _call<bool>('share', {'text': text, 'title': ?title}) ?? false;

  @override
  bool get canPickContact => true;

  @override
  Future<PickedContact?> pickContact() async {
    final picked = await _call<Map<Object?, Object?>>('pickContact', null);
    if (picked case {'name': final String name, 'phone': final String raw}) {
      final phone = cleanPhone(raw);
      if (phone.isNotEmpty) return (name: name.trim(), phone: phone);
    }
    return null;
  }
}

/// Android and the desktop apps: these features come from other plugins or are not needed.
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
