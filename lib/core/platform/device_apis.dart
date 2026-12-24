import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_apis_io.dart' if (dart.library.js_interop) 'device_apis_web.dart' as impl;

/// A contact the user picked on their phone.
typedef PickedContact = ({String name, String phone});

/// Small features of the browser or of the iPhone app, used when they exist: the icon badge, keeping the screen on, the
/// share sheet and the phone's contact picker. Each has a `can…` check, so the UI offers only what this device can do. A seam
/// so tests need no device.
abstract interface class DeviceApis {
  /// Shows [count] on the app icon (nothing when 0). The web app must be on the Home Screen; iOS also needs the notification
  /// permission, which this never asks for. Silent when unsupported.
  Future<void> setBadge(int count);

  bool get canKeepAwake;

  /// Keeps the screen from switching off while the app is open (a browser releases it whenever the app is hidden; it is
  /// taken again on return).
  Future<void> keepAwake(bool on);

  bool get canShare;

  /// Opens the system share sheet. False when it is not there or the user closed it.
  Future<bool> share({required String text, String? title});

  /// True in the iPhone app and where the browser has a contact picker (Chrome on Android). iOS Safari has none.
  bool get canPickContact;

  /// Opens the phone's contact list; a contact with several numbers lets the person choose one. Null when the
  /// user closed it, or nothing usable was picked.
  Future<PickedContact?> pickContact();
}

final deviceApisProvider = Provider<DeviceApis>((ref) => impl.createDeviceApis());
