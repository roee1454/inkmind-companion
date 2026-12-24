import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_permission_io.dart' if (dart.library.js_interop) 'notification_permission_web.dart' as impl;

/// Where the app stands with showing system notifications on this device.
enum NotificationPermission {
  /// Allowed, or nothing to ask: Linux, Windows and Android before 13 have no permission dialog.
  granted,

  /// Not decided yet: the system dialog can still be opened (once the user taps a button).
  undecided,

  /// Refused. The system will not ask again; only the device (or browser) settings can change it.
  blocked,

  /// The web app on an iPhone or iPad outside the home screen: Safari has no notifications API there at all.
  /// The app has to be added to the home screen first (iOS 16.4 or later).
  installFirst,

  /// This device or browser cannot show notifications, or none can reach this copy of the app (an iPhone app built
  /// without a Firebase project, or signed by a free Apple account).
  unsupported,
}

/// Asking for, and checking, the permission to show notifications. A seam so tests need no device.
abstract interface class NotificationPermissionService {
  /// The current state. Never opens a dialog.
  Future<NotificationPermission> status();

  /// Opens the system's own dialog and resolves to what the user chose.
  ///
  /// Call it straight from the tap of a button, as the first thing the handler does: iOS and the browsers drop the
  /// request when it does not come from a user gesture (so no `await` before it).
  Future<NotificationPermission> request();

  /// Opens the page of the device settings where the user can allow notifications. False when there is none to open
  /// (the web), so the caller shows the steps instead.
  Future<bool> openSettings();
}

final notificationPermissionServiceProvider = Provider<NotificationPermissionService>((ref) => impl.createNotificationPermissionService());
