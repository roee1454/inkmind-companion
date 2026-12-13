import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'local_notifier.dart';

LocalNotifier createLocalNotifier() => Platform.isAndroid ? _AndroidLocalNotifier() : const _Unavailable();

class _Unavailable implements LocalNotifier {
  const _Unavailable();

  @override
  bool get available => false;

  @override
  Future<void> init({required void Function(String payload) onTap}) async {}

  @override
  Future<String?> launchPayload() async => null;

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {}
}

class _AndroidLocalNotifier implements LocalNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = AndroidNotificationDetails(
    'messages',
    'הודעות ועדכונים',
    channelDescription: 'הודעות חדשות מלקוחות, תורים ועדכוני מערכת',
    importance: Importance.high,
    priority: Priority.high,
  );

  @override
  bool get available => true;

  @override
  Future<void> init({required void Function(String payload) onTap}) async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) onTap(payload);
      },
    );
    _ready = true;
  }

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    final payload = details.notificationResponse?.payload;
    return payload == null || payload.isEmpty ? null : payload;
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) => _plugin.show(
    id: id,
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(android: _channel),
    payload: payload,
  );
}
