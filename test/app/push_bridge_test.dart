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

class _FakeDevices implements DevicesRepository {
  final registered = <String>[];
  @override
  Future<String?> vapidKey() async => 'KEY';
  @override
  Future<void> registerWebPush({required String endpoint, required String p256dh, required String auth, String? userAgent}) async => registered.add(endpoint);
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

void main() {
  testWidgets('a signed-in browser with permission registers its subscription; a tapped notification opens its page; sign-out drops it', (tester) async {
    final platform = _FakePlatform();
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
      notificationPermissionServiceProvider.overrideWithValue(FakePermission(NotificationPermission.granted)),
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

    await container.read(sessionProvider.notifier).adopt(sessionOf());
    await tester.pump();
    await tester.pump();
    expect(devices.registered, ['https://push.example/1']);

    platform.opened.add('/conversations/abc');
    await tester.pump();
    await tester.pump();
    expect(visited, ['abc']);
    expect(container.read(pendingPushLinkProvider), isNull);

    await container.read(sessionProvider.notifier).logout();
    await tester.pump();
    await tester.pump();
    expect(platform.unsubscribed, 1);
  });
}
