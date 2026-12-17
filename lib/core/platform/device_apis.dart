import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_apis_stub.dart' if (dart.library.js_interop) 'device_apis_web.dart' as impl;

/// A contact the user picked on their phone.
typedef PickedContact = ({String name, String phone});

/// Small browser features the app uses when they exist: the icon badge, keeping the screen on, the share sheet and the
/// phone's contact picker. Each has a `can…` check, so the UI offers only what this device can do. A seam so tests need no
/// browser.
abstract interface class DeviceApis {
  /// Shows [count] on the app icon (nothing when 0). Needs the app on the Home Screen, and on iOS the notification
  /// permission. Silent when unsupported.
  Future<void> setBadge(int count);

  bool get canKeepAwake;

  /// Keeps the screen from switching off while the app is open (the browser releases it whenever the app is hidden; it is
  /// taken again on return).
  Future<void> keepAwake(bool on);

  bool get canShare;

  /// Opens the system share sheet. False when it is not there or the user closed it.
  Future<bool> share({required String text, String? title});

  /// True only where the browser has a contact picker (Chrome on Android). iOS Safari has none.
  bool get canPickContact;

  /// Opens the phone's contact list. Null when the user closed it, or nothing usable was picked.
  Future<PickedContact?> pickContact();
}

final deviceApisProvider = Provider<DeviceApis>((ref) => impl.createDeviceApis());
