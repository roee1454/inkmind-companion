import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/api_providers.dart';
import '../core/auth/session.dart';
import '../core/auth/session_controller.dart';
import '../core/live/live_events.dart';
import '../core/platform/notification_permission.dart';
import '../core/push/devices_repository.dart';
import '../core/push/local_notifier.dart';
import '../core/push/push_links.dart';
import '../core/push/push_platform.dart';
import '../core/routing/route_guard.dart';
import '../features/notifications/data/notification_models.dart';
import '../features/notifications/data/notifications_repository.dart';
import '../features/notifications/logic/notification_format.dart';
import '../features/notifications/permission/notification_permission_state.dart';
import 'app_router.dart';

/// Makes notifications reach the person, once they are signed in and have allowed them:
/// - web: subscribes the browser to Web Push and tells the server (the service worker shows the pushes);
/// - Android: no push service; while the app runs, the realtime stream announces a new notification and the app shows it;
/// - every platform: a tapped notification opens the page it is about.
class PushBridge extends ConsumerStatefulWidget {
  const PushBridge({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushBridge> createState() => _PushBridgeState();
}

class _PushBridgeState extends ConsumerState<PushBridge> {
  StreamSubscription<String>? _opened;
  StreamSubscription<LiveEvent>? _live;
  bool _wasSignedIn = false;
  bool _registered = false;
  bool _syncing = false;
  bool _notifierReady = false;
  final _shown = <String>{};

  @override
  void initState() {
    super.initState();
    final launch = ref.read(pushPlatformProvider).launchLink;
    if (launch != null) ref.read(pendingPushLinkProvider.notifier).open(launch);
    _opened = ref.read(pushPlatformProvider).openedLinks.listen(ref.read(pendingPushLinkProvider.notifier).open);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    unawaited(_opened?.cancel());
    unawaited(_live?.cancel());
    super.dispose();
  }

  bool get _mock => ref.read(appConfigProvider).useMockApi;

  Future<void> _sync() async {
    if (!mounted || _mock || _syncing) return;
    _syncing = true;
    try {
      final signedIn = ref.read(sessionProvider) is SignedIn;
      if (!signedIn) {
        if (_wasSignedIn) await _signedOut();
        _wasSignedIn = false;
        return;
      }
      _wasSignedIn = true;
      final permission = ref.read(notificationPermissionProvider).value;
      if (permission == NotificationPermission.granted) {
        await _registerWebPush();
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
    unawaited(_live?.cancel());
    _live = null;
    // The next person to sign in on this browser must not receive this one's pushes.
    await ref.read(pushPlatformProvider).unsubscribe();
  }

  Future<void> _registerWebPush() async {
    final platform = ref.read(pushPlatformProvider);
    if (_registered || !platform.supportsWebPush) return;
    final repo = ref.read(devicesRepositoryProvider);
    final key = await repo.vapidKey();
    if (key == null || key.isEmpty) return; // the server has no Web Push configured
    final subscription = await platform.subscribe(key);
    if (subscription == null) return;
    await repo.registerWebPush(endpoint: subscription.endpoint, p256dh: subscription.p256dh, auth: subscription.auth);
    _registered = true;
  }

  Future<void> _startLocalNotifications() async {
    final notifier = ref.read(localNotifierProvider);
    if (!notifier.available) return;
    if (!_notifierReady) {
      _notifierReady = true;
      await notifier.init(onTap: ref.read(pendingPushLinkProvider.notifier).open);
      final launch = await notifier.launchPayload();
      if (launch != null) ref.read(pendingPushLinkProvider.notifier).open(launch);
    }
    // Listening keeps the stream open for the whole signed-in session, not only while a screen shows it.
    _live ??= ref.read(liveEventsProvider).stream.where((e) => e.type == 'notification.created').listen(_onCreated);
  }

  Future<void> _onCreated(LiveEvent event) async {
    final id = event.data['notificationId'] as String?;
    if (id == null || !_shown.add(id)) return;
    // The person is looking at the app: its own badges and lists already change.
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) return;
    try {
      final page = await ref.read(notificationsRepositoryProvider).list(limit: 10);
      for (final n in page.items) {
        if (n.id != id || n.read) continue;
        await ref.read(localNotifierProvider).show(
          id: id.hashCode & 0x7fffffff,
          title: n.kind == NotificationKind.whatsapp ? 'הודעה חדשה: ${n.title}' : n.title,
          body: n.message,
          payload: n.link ?? Paths.notifications,
        );
      }
    } on Object catch (error) {
      debugPrint('local notification failed: $error');
    }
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
    ref.listen(sessionProvider, (_, _) => _sync());
    ref.listen(notificationPermissionProvider, (_, _) => _sync());
    ref.listen(pendingPushLinkProvider, (_, link) {
      if (link != null) _sync();
    });
    return widget.child;
  }
}
