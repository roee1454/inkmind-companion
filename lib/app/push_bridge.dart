import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_providers.dart';
import '../core/auth/session.dart';
import '../core/auth/session_controller.dart';
import '../core/platform/notification_permission.dart';
import '../core/push/background_service.dart';
import '../core/push/devices_repository.dart';
import '../core/push/fcm_registration.dart';
import '../core/push/local_notifier.dart';
import '../core/push/push_links.dart';
import '../core/push/push_platform.dart';
import '../core/routing/route_guard.dart';
import '../features/notifications/logic/notification_format.dart';
import '../features/notifications/permission/notification_permission_state.dart';
import 'app_router.dart';
import 'theme_mode.dart' show themePrefsProvider;

/// Makes notifications reach the person, once they are signed in and have allowed them:
/// - web: subscribes the browser to Web Push and tells the server (the service worker shows the pushes);
/// - Android: no push service; while the app runs, the realtime stream announces a new notification and the app shows it;
/// - iPhone: registers the phone's Firebase token with the server, and iOS shows the pushes;
/// - every platform: a tapped notification opens the page it is about.
class PushBridge extends ConsumerStatefulWidget {
  const PushBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushBridge> createState() => _PushBridgeState();
}

class _PushBridgeState extends ConsumerState<PushBridge>
    with WidgetsBindingObserver {
  StreamSubscription<String>? _opened;
  FcmRegistration? _fcm;
  Timer? _beat;
  bool _wasSignedIn = false;
  bool _registered = false;
  bool _syncing = false;
  bool _notifierReady = false;

  @override
  void initState() {
    super.initState();
    final launch = ref.read(pushPlatformProvider).launchLink;
    if (launch != null) ref.read(pendingPushLinkProvider.notifier).open(launch);
    _opened = ref
        .read(pushPlatformProvider)
        .openedLinks
        .listen(ref.read(pendingPushLinkProvider.notifier).open);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sendBeat();

  @override
  void dispose() {
    unawaited(_opened?.cancel());
    _fcm?.stop();
    _beat?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get _mock => ref.read(appConfigProvider).useMockApi;

  Future<void> _sync() async {
    if (!mounted || _mock || _syncing) return;
    _syncing = true;
    try {
      final session = ref.read(sessionProvider);
      if (session is! SignedIn) {
        // An iPhone may start signed out and still hold a token: the sign-out was offline, or the session ended meanwhile.
        final mayHoldToken = session is SignedOut && ref.read(pushPlatformProvider).supportsFcm;
        if (_wasSignedIn || mayHoldToken) await _signedOut();
        _wasSignedIn = false;
        return;
      }
      _wasSignedIn = true;
      final permission = ref.read(notificationPermissionProvider).value;
      if (permission == NotificationPermission.granted) {
        await _registerWebPush();
        _registerFcm();
        await _startLocalNotifications();
      }
      _openPending();
    } on Object catch (error, stack) {
      // Notifications are never worth breaking the app for.
      debugPrint('push setup failed: $error\n$stack');
    } finally {
      _syncing = false;
    }
  }

  Future<void> _signedOut() async {
    _registered = false;
    _fcm?.stop();
    _fcm = null;
    _beat?.cancel();
    _beat = null;
    await ref.read(backgroundServiceProvider).stop();
    // The next person to sign in on this device must not receive this one's pushes.
    await ref.read(pushPlatformProvider).unsubscribe();
  }

  Future<void> _registerWebPush() async {
    final platform = ref.read(pushPlatformProvider);
    if (_registered || !platform.supportsWebPush) return;
    final repo = ref.read(devicesRepositoryProvider);
    final key = await repo.vapidKey();
    if (key == null || key.isEmpty)
      return; // the server has no Web Push configured
    final subscription = await platform.subscribe(key);
    if (subscription == null) return;
    await repo.registerWebPush(
      endpoint: subscription.endpoint,
      p256dh: subscription.p256dh,
      auth: subscription.auth,
    );
    _registered = true;
  }

  /// Not awaited: Apple may take seconds to answer, and a tapped notification must not wait for that.
  void _registerFcm() {
    final platform = ref.read(pushPlatformProvider);
    if (!platform.supportsFcm) return;
    _fcm ??= FcmRegistration(platform, ref.read(devicesRepositoryProvider));
    unawaited(_fcm!.sync());
  }

  Future<void> _startLocalNotifications() async {
    final notifier = ref.read(localNotifierProvider);
    if (!notifier.available) return;
    if (!_notifierReady) {
      _notifierReady = true;
      await notifier.init(
        onTap: ref.read(pendingPushLinkProvider.notifier).open,
      );
      final launch = await notifier.launchPayload();
      if (launch != null)
        ref.read(pendingPushLinkProvider.notifier).open(launch);
    }
    final service = ref.read(backgroundServiceProvider);
    if (!service.available) return;
    // The service keeps the connection to the server open while the app is in the background or closed, and shows the
    // notifications; the app hands it its token and answers when it needs a fresh one.
    service.onTokenRequested(() => unawaited(_refreshForService()));
    service.onServiceReady(() {
      _sendToken();
      _sendBeat();
    });
    await service.start(apiBaseUrl: ref.read(appConfigProvider).apiBaseUrl);
    // The timer first: [_sendBeat] does nothing without it, so the first beat used to be lost.
    _beat ??= Timer.periodic(const Duration(seconds: 20), (_) => _sendBeat());
    _sendToken();
    _sendBeat();
    await _askBatteryOnce(service);
  }

  void _sendToken() {
    final token = ref.read(sessionTokensProvider).accessToken;
    if (token != null)
      ref.read(backgroundServiceProvider).sendAccessToken(token);
  }

  void _sendBeat() {
    if (_beat == null) return;
    ref
        .read(backgroundServiceProvider)
        .beat(
          onScreen:
              WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed,
        );
  }

  Future<void> _refreshForService() async {
    await ref.read(sessionProvider.notifier).refresh();
    _sendToken();
  }

  /// Once: the system's own dialog to let the connection run without battery limits (without it some phones stop it).
  Future<void> _askBatteryOnce(BackgroundService service) async {
    final prefs = ref.read(themePrefsProvider);
    if (prefs == null || prefs.getBool('battery_exemption_asked') == true)
      return;
    await prefs.setBool('battery_exemption_asked', true);
    await service.requestUnrestrictedBattery();
  }

  void _openPending() {
    final link = ref.read(pendingPushLinkProvider);
    if (link == null) return;
    ref.read(pendingPushLinkProvider.notifier).clear();
    final route = appRouteForLink(link) ?? Paths.notifications;
    ref.read(routerProvider).go(route);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionProvider, (_, next) {
      if (next is SignedIn) _sendToken();
      _sync();
    });
    ref.listen(notificationPermissionProvider, (_, _) => _sync());
    ref.listen(pendingPushLinkProvider, (_, link) {
      if (link != null) _sync();
    });
    return widget.child;
  }
}
