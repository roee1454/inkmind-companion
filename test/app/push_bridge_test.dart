import 'dart:async';

import 'package:companion/app/app_router.dart';
import 'package:companion/app/push_bridge.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/core/push/devices_repository.dart';
import 'package:companion/core/push/local_notifier.dart';
import 'package:companion/core/push/push_links.dart';
import 'package:companion/core/push/push_platform.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../features/notifications/notification_permission_fake.dart';
import '../support/fakes.dart';

class _FakePlatform implements PushPlatform {
  final opened = StreamController<String>.broadcast();
  var subscribed = 0;
  var unsubscribed = 0;
  @override
  bool get supportsWebPush => true;
  @override
  bool get supportsFcm => false;
  @override
  Future<String?> fcmToken() async => null;
  @override
  Stream<String> get renewedFcmTokens => const Stream.empty();
  @override
  Future<WebPushSubscription?> subscribe(String key) async {
    subscribed++;
    return const WebPushSubscription(endpoint: 'https://push.example/1', p256dh: 'p', auth: 'a');
  }

  @override
  Future<void> unsubscribe() async => unsubscribed++;
  @override
  Stream<String> get openedLinks => opened.stream;
  @override
  String? get launchLink => null;
}

/// The iPhone app: tokens the test hands out, one [Completer] for each time the app asks.
class _FakeIphone extends _FakePlatform {
  final asked = <Completer<String?>>[];
  final renewed = StreamController<String>.broadcast();
  @override
  bool get supportsWebPush => false;
  @override
  bool get supportsFcm => true;
  @override
  Future<String?> fcmToken() {
    asked.add(Completer());
    return asked.last.future;
  }

  @override
  Stream<String> get renewedFcmTokens => renewed.stream;
}

class _FakeDevices implements DevicesRepository {
  final registered = <String>[];
  @override
  Future<String?> vapidKey() async => 'KEY';
  @override
  Future<void> registerWebPush({required String endpoint, required String p256dh, required String auth, String? userAgent}) async => registered.add(endpoint);

  /// How many registrations of a Firebase token fail before one succeeds.
  var failures = 0;
  @override
  Future<void> registerFcm(String token) async {
    if (failures-- > 0) throw Exception('offline');
    registered.add('fcm:$token');
  }
}

class _NoNotifier implements LocalNotifier {
  @override
  bool get available => false;
  @override
  Future<void> init({required void Function(String payload) onTap}) async {}
  @override
  Future<String?> launchPayload() async => null;
  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {}
}

/// The bridge over an app with a chat page, signed out.
Future<({ProviderContainer container, _FakeDevices devices, List<String> visited})> _pump(WidgetTester tester, PushPlatform platform, {NotificationPermission permission = NotificationPermission.granted}) async {
  final devices = _FakeDevices();
  final visited = <String>[];
  final router = GoRouter(
    initialLocation: '/chats',
    routes: [
      GoRoute(path: '/chats', builder: (_, _) => const SizedBox(), routes: [
        GoRoute(path: ':id', builder: (_, s) {
          visited.add(s.pathParameters['id']!);
          return const SizedBox();
        }),
      ]),
      GoRoute(path: '/notifications', builder: (_, _) => const SizedBox()),
    ],
  );
  final container = ProviderContainer(overrides: [
    authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
    tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
    appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: 'http://x')),
    notificationPermissionServiceProvider.overrideWithValue(FakePermission(permission)),
    pushPlatformProvider.overrideWithValue(platform),
    devicesRepositoryProvider.overrideWithValue(devices),
    localNotifierProvider.overrideWithValue(_NoNotifier()),
    routerProvider.overrideWithValue(router),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: WidgetsApp.router(
      color: const Color(0xFF000000),
      routerConfig: router,
      builder: (context, child) => PushBridge(child: child ?? const SizedBox()),
    ),
  ));
  await _settle(tester);
  return (container: container, devices: devices, visited: visited);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('a signed-in browser with permission registers its subscription; a tapped notification opens its page; sign-out drops it', (tester) async {
    final platform = _FakePlatform();
    final (:container, :devices, :visited) = await _pump(tester, platform);

    await container.read(sessionProvider.notifier).adopt(sessionOf());
    await _settle(tester);
    expect(devices.registered, ['https://push.example/1']);

    platform.opened.add('/conversations/abc');
    await _settle(tester);
    expect(visited, ['abc']);
    expect(container.read(pendingPushLinkProvider), isNull);

    expect(platform.unsubscribed, 0);
    await container.read(sessionProvider.notifier).logout();
    await _settle(tester);
    expect(platform.unsubscribed, 1);
  });

  group('on an iPhone', () {
    testWidgets('the Firebase token is registered after sign-in, and again when it is renewed', (tester) async {
      final platform = _FakeIphone();
      final (:container, :devices, visited: _) = await _pump(tester, platform);
      expect(platform.asked, isEmpty);

      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      platform.asked.single.complete('one');
      await _settle(tester);
      expect(devices.registered, ['fcm:one']);

      platform.renewed.add('two');
      await _settle(tester);
      expect(devices.registered, ['fcm:one', 'fcm:two']);
      expect(platform.subscribed, 0);
    });

    testWidgets('no token is asked for without the permission', (tester) async {
      final platform = _FakeIphone();
      final (:container, :devices, visited: _) = await _pump(tester, platform, permission: NotificationPermission.undecided);
      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      expect(platform.asked, isEmpty);
      expect(devices.registered, isEmpty);
    });

    testWidgets('a tapped notification opens its page while Apple has not answered yet', (tester) async {
      final platform = _FakeIphone();
      final (:container, devices: _, :visited) = await _pump(tester, platform);
      // The tap that opened the closed app: before sign-in, so it waits.
      platform.opened.add('/conversations/abc');
      await _settle(tester);
      expect(visited, isEmpty);

      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      expect(platform.asked.single.isCompleted, isFalse);
      expect(visited, ['abc']);
    });

    testWidgets('a registration that failed is tried again when the session is next refreshed', (tester) async {
      final platform = _FakeIphone();
      final (:container, :devices, visited: _) = await _pump(tester, platform);
      devices.failures = 1;
      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      platform.asked.single.complete('one');
      await _settle(tester);
      expect(devices.registered, isEmpty);

      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      platform.asked.last.complete('one');
      await _settle(tester);
      expect(devices.registered, ['fcm:one']);
    });

    testWidgets("sign-out removes the token, and an answer that comes late is not registered for the next person", (tester) async {
      final platform = _FakeIphone();
      final (:container, :devices, visited: _) = await _pump(tester, platform);
      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      final before = platform.unsubscribed;
      await container.read(sessionProvider.notifier).logout();
      await _settle(tester);
      expect(platform.unsubscribed, before + 1);

      await container.read(sessionProvider.notifier).adopt(sessionOf());
      await _settle(tester);
      platform.asked.first.complete('of the one before');
      platform.asked.last.complete('mine');
      await _settle(tester);
      expect(devices.registered, ['fcm:mine']);
    });

    testWidgets('an app that starts signed out removes a token left from before', (tester) async {
      final platform = _FakeIphone();
      await _pump(tester, platform);
      expect(platform.unsubscribed, greaterThan(0));
    });
  });
}
