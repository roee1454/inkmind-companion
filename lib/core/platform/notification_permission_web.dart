import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'notification_permission.dart';

NotificationPermissionService createNotificationPermissionService() => const _WebNotificationPermission();

class _WebNotificationPermission implements NotificationPermissionService {
  const _WebNotificationPermission();

  /// Safari on iOS/iPadOS only has the Notification API in an app added to the home screen (16.4+).
  bool get _hasApi => web.window.has('Notification');

  String get _ua => web.window.navigator.userAgent;

  bool get _ios =>
      RegExp(r'iPhone|iPad|iPod').hasMatch(_ua) ||
      // iPadOS reports itself as a Mac.
      (_ua.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1);

  bool get _standalone {
    if (web.window.matchMedia('(display-mode: standalone)').matches) return true;
    return (web.window.navigator as JSObject).getProperty<JSAny?>('standalone'.toJS).dartify() == true;
  }

  NotificationPermission _fromString(String s) => switch (s) {
    'granted' => NotificationPermission.granted,
    'denied' => NotificationPermission.blocked,
    _ => NotificationPermission.undecided,
  };

  @override
  Future<NotificationPermission> status() async {
    if (!_hasApi) return _ios && !_standalone ? NotificationPermission.installFirst : NotificationPermission.unsupported;
    return _fromString(web.Notification.permission);
  }

  @override
  Future<NotificationPermission> request() {
    if (!_hasApi) return status();
    // The browser call is made right here, in the same turn as the tap: an `await` first would end the user gesture
    // that iOS and Chrome require, and the request would be refused silently.
    final asked = web.Notification.requestPermission().toDart;
    return asked.then((result) => _fromString(result.toDart));
  }

  /// A page cannot open the browser's (or iOS's) settings; the caller explains where to find them.
  @override
  Future<bool> openSettings() async => false;
}
