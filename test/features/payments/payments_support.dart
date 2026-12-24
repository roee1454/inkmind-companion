import '../../support/finders.dart';
import 'dart:async';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/calendar/data/calendar_repository.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:companion/features/payments/data/payment_models.dart';
import 'package:companion/features/payments/data/payments_repository.dart';
import 'package:companion/features/payments/screens/payments_screen.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';

ApiClient mockClient({String preset = 'standard'}) => ApiClient(
  config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
  session: const NoSession(),
  adapter: MockApiAdapter(latency: Duration.zero, presetId: preset),
);

/// The real repository over the offline server, so the screen runs against the same answers the web mock gives.
PaymentsRepository mockPaymentsRepository({String preset = 'standard'}) {
  final api = mockClient(preset: preset).api;
  return PaymentsRepository(api, ProjectsRepository(api), CalendarRepository(api));
}

/// A repository that can be made to fail, to wait, or to answer with another overview, to see every state of the page.
class FlakyPaymentsRepository implements PaymentsRepository {
  FlakyPaymentsRepository(this._inner);
  final PaymentsRepository _inner;
  AppError? failure;

  /// While set, reads wait for it (the loading state).
  Completer<void>? hold;

  /// Answers this instead of asking the server.
  PaymentsOverview? answer;

  /// Fails only the "mark as paid" call.
  AppError? actionFailure;

  @override
  Future<PaymentsOverview> overview({DateTime? now}) async {
    await hold?.future;
    final e = failure;
    if (e != null) throw e;
    return answer ?? _inner.overview(now: now);
  }

  @override
  Future<void> markDepositPaid(String appointmentId, {int? amount}) async {
    final e = actionFailure;
    if (e != null) throw e;
    return _inner.markDepositPaid(appointmentId, amount: amount);
  }
}

/// The offline server reads its JSON from the asset bundle, which is real I/O the test clock cannot wait for.
Future<void> warmUp(WidgetTester tester) => tester.runAsync(() async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  for (final path in manifest.listAssets()) {
    if (path.startsWith('assets/mock/') && path.endsWith('.json')) await rootBundle.loadString(path);
  }
}).then((_) {});

class PumpedPayments {
  PumpedPayments(this.container, this.router);
  final ProviderContainer container;
  final GoRouter router;
  String get location => topLocation(router).path;
}

Future<PumpedPayments> pumpPayments(WidgetTester tester, PaymentsRepository repo, {Size size = const Size(560, 1000), bool settle = true}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await warmUp(tester);
  final container = ProviderContainer(
    overrides: [
      paymentsRepositoryProvider.overrideWithValue(repo),
      // The money of one project, behind a debt, comes from the projects repository.
      projectsRepositoryProvider.overrideWithValue(ProjectsRepository(mockClient().api)),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
      onboardingRepositoryProvider.overrideWithValue(FakeOnboardingRepository()),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        // The computer's frame says that its pages stand on the card look's ground.
        builder: (_, _) => size.width >= Breakpoints.desktop ? const DeskScope(desk: Desk.page, child: PaymentsScreen()) : const PaymentsScreen(),
      ),
      GoRoute(path: '/projects/:id', builder: (_, s) => Scaffold(body: Text('project ${s.pathParameters['id']}'))),
      GoRoute(path: '/chats/:id', builder: (_, s) => Scaffold(body: Text('thread ${s.pathParameters['id']}'))),
      GoRoute(path: '/customers/:id', builder: (_, s) => Scaffold(body: Text('customer ${s.pathParameters['id']}'))),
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
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        routerConfig: router,
      ),
    ),
  );
  if (settle) await settlePayments(tester);
  return PumpedPayments(container, router);
}

/// Skeletons pulse forever, so pumpAndSettle would never return: advance a fixed time instead. Between pumps the real clock turns
/// for a moment, which is what lets the offline server's own async work finish.
Future<void> settlePayments(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
