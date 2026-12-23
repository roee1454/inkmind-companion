import 'dart:async';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../auth/token_store.dart';
import '../live/live_events.dart';
import '../api/session_tokens.dart';
import 'background_service.dart';
import 'local_notifier_io.dart';

BackgroundService createBackgroundService() => Platform.isAndroid ? _AndroidBackgroundService() : const _Unavailable();

class _Unavailable implements BackgroundService {
  const _Unavailable();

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

const _baseUrlKey = 'api_base_url';

/// The app side: starts and stops the service and talks to its isolate.
class _AndroidBackgroundService implements BackgroundService {
  bool _initialized = false;
  void Function()? _tokenRequested;
  void Function()? _ready;

  void _init() {
    if (_initialized) return;
    _initialized = true;
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.addTaskDataCallback((data) {
      if (data is! Map) return;
      if (data['type'] == 'need-token') _tokenRequested?.call();
      if (data['type'] == 'ready') _ready?.call();
    });
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'inkmind_connection',
        channelName: 'חיבור להתראות',
        channelDescription: 'מציג שהאפליקציה מחוברת וקולטת התראות גם ברקע',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(),
      foregroundTaskOptions: ForegroundTaskOptions(
        // A slow tick: the handler only uses it to notice a dead connection.
        eventAction: ForegroundTaskEventAction.repeat(30000),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowAutoRestart: true,
        stopWithTask: false,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  @override
  bool get available => true;

  @override
  Future<void> start({required String apiBaseUrl}) async {
    _init();
    await FlutterForegroundTask.saveData(key: _baseUrlKey, value: apiBaseUrl);
    if (await FlutterForegroundTask.isRunningService) return;
    final result = await FlutterForegroundTask.startService(
      serviceTypes: [ForegroundServiceTypes.remoteMessaging],
      notificationTitle: 'INKMIND מחובר',
      notificationText: 'מקבל התראות על הודעות ותורים',
      callback: startPushService,
    );
    if (result is ServiceRequestFailure) debugPrint('push service did not start: ${result.error}');
  }

  @override
  Future<void> stop() async {
    _init();
    if (await FlutterForegroundTask.isRunningService) await FlutterForegroundTask.stopService();
  }

  @override
  void sendAccessToken(String token) => FlutterForegroundTask.sendDataToTask({'type': 'token', 'token': token});

  @override
  void beat({required bool onScreen}) => FlutterForegroundTask.sendDataToTask({'type': 'beat', 'onScreen': onScreen});

  @override
  void onTokenRequested(void Function() handler) {
    _init();
    _tokenRequested = handler;
  }

  @override
  void onServiceReady(void Function() handler) {
    _init();
    _ready = handler;
  }

  @override
  Future<bool> requestUnrestrictedBattery() async {
    if (await FlutterForegroundTask.isIgnoringBatteryOptimizations) return false;
    return FlutterForegroundTask.requestIgnoreBatteryOptimization();
  }
}

// ---- the service's own isolate -------------------------------------------------------------------------------------

@pragma('vm:entry-point')
void startPushService() => FlutterForegroundTask.setTaskHandler(_PushTaskHandler());

/// Tokens in the service. The app (when it runs) hands over its access token and refreshes it; when the app is closed the
/// service refreshes with the stored refresh token itself. Never both: refresh tokens are single use.
class _ServiceSession implements SessionTokens {
  _ServiceSession(this.baseUrl);

  final String baseUrl;
  final _store = SecureTokenStore();
  final _http = Dio(BaseOptions(connectTimeout: const Duration(seconds: 15), receiveTimeout: const Duration(seconds: 20)));

  @override
  String? accessToken;
  DateTime _lastBeat = DateTime.fromMillisecondsSinceEpoch(0);
  bool onScreen = false;
  Completer<void>? _waiting;

  bool get appRunning => DateTime.now().difference(_lastBeat) < const Duration(seconds: 90);

  void beat({required bool onScreenNow}) {
    _lastBeat = DateTime.now();
    onScreen = onScreenNow;
  }

  void received(String token) {
    accessToken = token;
    _waiting?.complete();
  }

  @override
  Future<bool> refresh() async {
    if (appRunning) {
      final before = accessToken;
      final waiting = _waiting = Completer<void>();
      FlutterForegroundTask.sendDataToMain({'type': 'need-token'});
      await waiting.future.timeout(const Duration(seconds: 20), onTimeout: () {});
      return accessToken != before;
    }
    return _selfRefresh();
  }

  Future<bool> _selfRefresh() async {
    final stored = await _store.read();
    if (stored == null) {
      await FlutterForegroundTask.stopService(); // signed out
      return false;
    }
    try {
      final response = await _http.post<Map<String, dynamic>>('$baseUrl/v1/auth/refresh', data: {'refreshToken': stored});
      final body = response.data!;
      final next = body['refreshToken'] as String?;
      if (next != null) await _store.write(next);
      accessToken = body['accessToken'] as String;
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode ?? 0;
      if (status >= 400 && status < 500) await FlutterForegroundTask.stopService(); // the session is over
      return false;
    }
  }

  Future<Map<String, dynamic>?> get(String path) async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _http.get<Map<String, dynamic>>('$baseUrl$path', options: Options(headers: {'Authorization': 'Bearer $accessToken'}));
        return response.data;
      } on DioException catch (e) {
        if (e.response?.statusCode == 401 && attempt == 0 && await refresh()) continue;
        return null;
      }
    }
    return null;
  }
}

class _PushTaskHandler extends TaskHandler {
  _ServiceSession? _session;
  LiveEvents? _live;
  StreamSubscription<LiveEvent>? _sub;
  final _notifier = createLocalNotifier();
  final _shown = <String>{};

  String? _baseUrl;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    final baseUrl = _baseUrl = await FlutterForegroundTask.getData<String>(key: _baseUrlKey);
    if (baseUrl == null) {
      await FlutterForegroundTask.stopService();
      return;
    }
    _session = _ServiceSession(baseUrl);
    try {
      await _notifier.init(onTap: (_) {});
    } on Object catch (error, stack) {
      debugPrint('push service: notifications unavailable: $error\n$stack');
    }
    // Tells the app (when it runs) that this isolate listens now: anything it sent earlier was lost.
    FlutterForegroundTask.sendDataToMain({'type': 'ready'});
    await _connect();
  }

  /// Opens the stream once there is a token. Started by the app: it answers 'ready' with its token. Started by the system
  /// (boot, update, restart): nobody will, so the service refreshes with the stored token. Tried again on every tick until
  /// it works (no network at boot, the app slow to answer).
  Future<void> _connect() async {
    final session = _session;
    final baseUrl = _baseUrl;
    if (_live != null || _connecting || session == null || baseUrl == null) return;
    _connecting = true;
    try {
      if (session.accessToken == null) {
        await Future<void>.delayed(const Duration(seconds: 3));
        if (session.accessToken == null && !session.appRunning && !await session._selfRefresh()) return;
      }
      if (session.accessToken == null) return;
      final live = _live = LiveEvents(baseUrl: baseUrl, session: session);
      _sub = live.stream.where((e) => e.type == 'notification.created').listen((e) => unawaited(_onCreated(e)));
    } finally {
      _connecting = false;
    }
  }

  bool _connecting = false;

  Future<void> _onCreated(LiveEvent event) async {
    final session = _session;
    final id = event.data['notificationId'] as String?;
    if (session == null || id == null || !_shown.add(id)) return;
    // The app is open on screen: its own lists and badges already change.
    if (session.appRunning && session.onScreen) return;
    // `alerting`: the server answers with nothing while this member's notifications are off.
    final page = await session.get('/v1/notifications?limit=10&alerting=true');
    final items = page?['items'];
    if (items is! List) return;
    for (final raw in items) {
      if (raw is! Map || raw['id'] != id || raw['read'] == true) continue;
      final title = raw['title'] as String? ?? 'INKMIND';
      final message = raw['message'] as String? ?? '';
      final whatsApp = raw['kind'] == 'whatsapp_message';
      try {
        await _notifier.show(
          id: id.hashCode & 0x7fffffff,
          title: whatsApp ? 'INKMIND' : title,
          body: whatsApp ? '\u200F$title: $message' : message,
          payload: (raw['link'] as String?) ?? '/notifications',
        );
      } on Object catch (error, stack) {
        debugPrint('push service: showing a notification failed: $error\n$stack');
      }
    }
  }

  @override
  void onReceiveData(Object data) {
    final session = _session;
    if (session == null || data is! Map) return;
    switch (data['type']) {
      case 'token':
        session.received(data['token'] as String);
      case 'beat':
        session.beat(onScreenNow: data['onScreen'] == true);
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) => unawaited(_connect());

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    await _sub?.cancel();
    _live?.dispose();
  }
}
