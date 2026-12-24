import '../../support/finders.dart';
import 'dart:async';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart' show sessionTokensProvider;
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/customers/data/customers_repository.dart';
import 'package:companion/features/notifications/data/notification_models.dart';
import 'package:companion/features/notifications/data/notifications_repository.dart';
import 'package:companion/features/notifications/screens/notifications_screen.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

/// The real repository over the offline server, so the screen runs against the same answers the web mock gives.
NotificationsRepository mockNotificationsRepository({
  String preset = 'standard',
}) => NotificationsRepository(
  ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero, presetId: preset),
  ).api,
);

CustomersRepository mockCustomersRepository() => CustomersRepository(
  ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero),
  ).api,
);

/// A repository that can be made to fail or to wait, to see the error, offline and loading states.
class FlakyNotificationsRepository implements NotificationsRepository {
  FlakyNotificationsRepository(this._inner);
  final NotificationsRepository _inner;
  AppError? failure;

  /// While set, list calls wait for it (the loading state).
  Completer<void>? hold;

  /// Fails only the mark-read and delete calls, not the lists.
  AppError? actionFailure;

  Future<T> _guard<T>(Future<T> Function() f) async {
    await hold?.future;
    final e = failure;
    if (e != null) throw e;
    return f();
  }

  @override
  Future<NotificationPage> list({
    NotificationKind? kind,
    String? cursor,
    int limit = 30,
  }) => _guard(() => _inner.list(kind: kind, cursor: cursor, limit: limit));

  @override
  Future<int> unreadCount({NotificationKind? kind}) =>
      _guard(() => _inner.unreadCount(kind: kind));

  @override
  Future<int> markRead(NotificationSelector selector) async {
    final e = actionFailure;
    if (e != null) throw e;
    return _inner.markRead(selector);
  }

  @override
  Future<int> delete(NotificationSelector selector) async {
    final e = actionFailure;
    if (e != null) throw e;
    return _inner.delete(selector);
  }
}

/// The offline server reads its JSON from the asset bundle, which is real I/O the test clock cannot wait for.
Future<void> warmUp(WidgetTester tester) => tester
    .runAsync(() async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      for (final path in manifest.listAssets()) {
        if (path.startsWith('assets/mock/') && path.endsWith('.json'))
          await rootBundle.loadString(path);
      }
    })
    .then((_) {});

class PumpedNotifications {
  PumpedNotifications(this.container, this.router);
  final ProviderContainer container;
  final GoRouter router;
  String get location => topLocation(router).path;
}

/// Pumps the notifications page in Hebrew on a phone-sized view, inside a router that knows the pages a notification links to.
Future<PumpedNotifications> pumpNotifications(
  WidgetTester tester,
  NotificationsRepository repo, {
  Size size = const Size(560, 900),
  bool settle = true,
  CustomersRepository? customers,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await warmUp(tester);
  // The setup chip in the header reads the session and the onboarding checklist; the fakes keep it off the platform.
  final container = ProviderContainer(
    overrides: [
      notificationsRepositoryProvider.overrideWithValue(repo),
      if (customers != null) ...[
        customersRepositoryProvider.overrideWithValue(customers),
        sessionTokensProvider.overrideWithValue(TokenHolder()..accessToken = 'token'),
      ],
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
      onboardingRepositoryProvider.overrideWithValue(
        FakeOnboardingRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        // The computer's frame says that its pages stand on the card look's ground.
        builder: (_, _) => size.width >= Breakpoints.desktop ? const DeskScope(desk: Desk.page, child: NotificationsScreen()) : const NotificationsScreen(),
      ),
      GoRoute(
        path: '/chats/:id',
        builder: (_, s) =>
            Scaffold(body: Text('thread ${s.pathParameters['id']}')),
      ),
      GoRoute(
        path: '/calendar',
        builder: (_, _) => const Scaffold(body: Text('calendar page')),
      ),
      GoRoute(
        path: '/settings/customer-bot',
        builder: (_, _) => const Scaffold(body: Text('bot page')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  if (settle) await settleNotifications(tester);
  return PumpedNotifications(container, router);
}

/// Skeletons pulse forever, so pumpAndSettle would never return: advance a fixed time instead. Between pumps the real clock turns
/// for a moment, which is what lets the offline server's own async work finish.
Future<void> settleNotifications(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
