import 'package:companion/features/onboarding/state/setup_state.dart';
import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/auth/session_controller.dart' show tokenStoreProvider;
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/bot_cards/data/bot_card_models.dart' show EstimateTerms;
import 'package:companion/features/projects/data/project_models.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/features/projects/screens/projects_screen.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart' show MemoryTokenStore;

/// The real repository over the offline server, so the screens run against the same answers the web mock gives.
ProjectsRepository mockProjectsRepository() => ProjectsRepository(mockApiClient().api);

/// One offline server. The projects and the calendar screens must share it to see each other's changes.
ApiClient mockApiClient() => ApiClient(
  config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
  session: const NoSession(),
  adapter: MockApiAdapter(latency: Duration.zero),
);

/// A repository whose board can be made to fail, to see the error and offline states.
class FlakyProjectsRepository implements ProjectsRepository {
  FlakyProjectsRepository(this._inner);
  final ProjectsRepository _inner;
  AppError? boardFailure;

  @override
  Future<ProjectBoard> board() async {
    final e = boardFailure;
    if (e != null) throw e;
    return _inner.board();
  }

  @override
  Future<ProjectDetail> details(String id) => _inner.details(id);
  @override
  Future<ProjectFinance> finance(String id) => _inner.finance(id);
  @override
  Future<ProjectDetail> update(String id, ProjectEdit edit) => _inner.update(id, edit);
  @override
  Future<void> sendEstimate(String id, EstimateTerms t) => _inner.sendEstimate(id, t);
  @override
  Future<ProjectDetail> markLost(String id, {required String reason, String? note}) => _inner.markLost(id, reason: reason, note: note);
  @override
  Future<ProjectDetail> complete(String id) => _inner.complete(id);
  @override
  Future<ProjectDetail> reopen(String id) => _inner.reopen(id);
  @override
  Future<void> attach(String projectId, String appointmentId) => _inner.attach(projectId, appointmentId);
  @override
  Future<String> split(String appointmentId) => _inner.split(appointmentId);
  @override
  Future<ProjectArtistMove> moveToArtist(String id, {required String staffId, bool moveAppointments = true, bool allowException = false, bool notifyCustomer = false}) =>
      _inner.moveToArtist(id, staffId: staffId, moveAppointments: moveAppointments, allowException: allowException, notifyCustomer: notifyCustomer);
}

/// The offline server reads its JSON from the asset bundle, which is real I/O the test clock cannot wait for.
/// Reading every mock file once up front leaves them in the bundle's cache, so the screens only wait on microtasks.
Future<void> warmUp(WidgetTester tester) => tester.runAsync(() async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  for (final path in manifest.listAssets()) {
    if (path.startsWith('assets/mock/') && path.endsWith('.json')) await rootBundle.loadString(path);
  }
}).then((_) {});

/// Pumps the projects page (or [page]) in Hebrew on a phone-sized view (or [size]).
Future<ProviderContainer> pumpProjects(WidgetTester tester, ProjectsRepository repo, {Size size = const Size(390, 844), bool settle = true, String? selectedId, Widget? page, List<Override> overrides = const []}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await warmUp(tester);
  // No one is signed in here, so the studio setup strip stays out of the way.
  final container = ProviderContainer(overrides: [projectsRepositoryProvider.overrideWithValue(repo), tokenStoreProvider.overrideWithValue(MemoryTokenStore()), visibleSetupProvider.overrideWithValue(null), ...overrides]);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: page ?? ProjectsScreen(selectedId: selectedId),
      ),
    ),
  );
  if (settle) await settleProjects(tester);
  return container;
}

/// Spinners turn forever, so pumpAndSettle would never return: advance a fixed time instead. Between pumps the real
/// clock turns for a moment, which is what lets the offline server's own async work (not tied to the test clock) finish.
Future<void> settleProjects(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
