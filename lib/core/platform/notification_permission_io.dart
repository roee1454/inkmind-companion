import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import '../push/apple_push_support.dart';
import 'notification_permission.dart';

NotificationPermissionService createNotificationPermissionService() => const _NativeNotificationPermission();

// macOS has no plugin for this: macos/Runner/MainFlutterWindow.swift answers on this channel.
const _macChannel = MethodChannel('inkmind/notification_permission');

class _NativeNotificationPermission implements NotificationPermissionService {
  const _NativeNotificationPermission();

  @override
  Future<NotificationPermission> status() async {
    if (Platform.isMacOS) return _mac('status');
    if (Platform.isIOS && !applePushPossible) return NotificationPermission.unsupported;
    if (Platform.isAndroid || Platform.isIOS) return _fromStatus(await Permission.notification.status);
    // Linux and Windows show desktop notifications without asking.
    return NotificationPermission.granted;
  }

  @override
  Future<NotificationPermission> request() async {
    if (Platform.isMacOS) return _mac('request');
    if (Platform.isIOS && !applePushPossible) return NotificationPermission.unsupported;
    if (Platform.isAndroid || Platform.isIOS) return _fromStatus(await Permission.notification.request());
    return NotificationPermission.granted;
  }

  @override
  Future<bool> openSettings() async {
    if (Platform.isAndroid || Platform.isIOS) return openAppSettings();
    if (Platform.isMacOS) return launchUrl(Uri.parse('x-apple.systempreferences:com.apple.Notifications-Settings.extension'));
    return false;
  }

  Future<NotificationPermission> _mac(String method) async {
    try {
      return switch (await _macChannel.invokeMethod<String>(method)) {
        'granted' => NotificationPermission.granted,
        'undecided' => NotificationPermission.undecided,
        'blocked' => NotificationPermission.blocked,
        _ => NotificationPermission.unsupported,
      };
    } on PlatformException {
      return NotificationPermission.unsupported;
    } on MissingPluginException {
      return NotificationPermission.unsupported;
    }
  }

  /// permission_handler reports "never asked" as `denied` (on iOS too) and only a refusal the system will not repeat
  /// as `permanentlyDenied`.
  NotificationPermission _fromStatus(PermissionStatus s) => switch (s) {
    PermissionStatus.granted || PermissionStatus.provisional || PermissionStatus.limited => NotificationPermission.granted,
    PermissionStatus.denied => NotificationPermission.undecided,
    PermissionStatus.permanentlyDenied => NotificationPermission.blocked,
    PermissionStatus.restricted => NotificationPermission.unsupported,
  };
}
