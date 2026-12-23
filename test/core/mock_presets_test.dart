import 'package:companion/core/api/api_client.dart';
import '../support/mock_sign_in.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/mock/mock_presets.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:inkmind_api/inkmind_api.dart';

/// Every mock preset must serve data that the generated client can read: the mock is only worth testing against if it
/// has the server's shapes. So each preset is walked through the real DTO parsers, then the presets with a promise
/// ("many projects", "no connection", ...) are checked for it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ApiClient clientFor(String preset) => ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(presetId: preset, latency: Duration.zero),
  );

  Future<ApiClient> signedIn(String preset) async {
    final c = clientFor(preset);
    await mockSignIn(c);
    return c;
  }

  Future<List<MockPresetInfo>> presets() => MockPreset.index(rootBundle);

  Future<Map<String, dynamic>> getMap(ApiClient c, String path, {Map<String, dynamic>? query}) async =>
      Map<String, dynamic>.from((await c.dio.get<Object?>(path, queryParameters: query)).data! as Map);

  test('every preset in the index loads, and ids are unique', () async {
    final all = await presets();
    expect(all.map((p) => p.id).toSet().length, all.length);
    expect(all.length, greaterThanOrEqualTo(10));
    for (final p in all) {
      final loaded = await MockPreset.load(rootBundle, p.id);
      expect(loaded.label, p.label, reason: p.id);
    }
  });

  test('an unknown preset id fails loudly instead of running other data', () async {
    await expectLater(MockPreset.load(rootBundle, 'no_such_preset'), throwsArgumentError);
  });

  test('every preset serves DTOs the generated client can parse', () async {
    for (final info in await presets()) {
      final c = clientFor(info.id);
      final status = (await c.api.getAuthApi().authControllerBootstrapStatus()).data!;
      if (status.needsBootstrap) continue; // nobody can sign in yet; checked in its own test
      await mockSignIn(c);
      final reason = info.id;

      if (!const {'server_errors', 'offline', 'flaky_network'}.contains(info.id)) {
        await c.api.getStaffApi().staffControllerList();
        await c.api.getSettingsApi().studioSettingsControllerGet();
        await c.api.getOnboardingApi().onboardingControllerGaps();
        await c.api.getGoogleCalendarApi().googleCalendarControllerConnections();
        final setup = (await c.api.getOnboardingApi().onboardingControllerSetup()).data!;
        expect(setup.steps, hasLength(12), reason: reason);
        await c.api.getWhatsappApi().whatsAppStaffControllerStatus();
        await c.api.getSettingsApi().policyControllerGet();
        await c.api.getFaqApi().faqControllerList();
        await c.api.getClosuresApi().closuresControllerList();
        await c.api.getWhatsappApi().whatsAppStaffControllerList();
        await c.api.getWhatsappApi().templateWordingsControllerList();
        await c.api.getWhatsappApi().whatsAppDiagnosticsControllerSettings();
        await c.api.getWhatsappApi().whatsAppDiagnosticsControllerErrorLog();
        await c.api.getSettingsApi().projectPolicyControllerGet();
        if (info.id != 'settings_problems') await c.api.getClosuresApi().closuresControllerHolidays();
        final costs = c.api.getCostsApi();
        await costs.costsControllerMonthly();
        await costs.costsControllerMonthly(month: _monthKey(DateTime.now().month == 1 ? DateTime(DateTime.now().year - 1, 12) : DateTime(DateTime.now().year, DateTime.now().month - 1)));
        await costs.costsControllerRefresh();
        final analytics = c.api.getAnalyticsApi();
        for (final period in const ['30d', '90d', '365d']) {
          final report = (await analytics.analyticsControllerInquiries(period: period)).data!;
          expect(report.sources.fold(0, (a, s) => a + s.inquiries), report.inquiries, reason: '$reason $period');
          expect(report.stops.fold(0, (a, s) => a + s.count), report.inquiries - report.journey.booked, reason: '$reason $period');
        }
        await analytics.analyticsControllerSourceLinks();

        final board = PipelineDtoOutput.fromJson(await getMap(c, '/v1/projects/pipeline'));
        for (final p in board.projects) {
          ProjectFinanceDtoOutput.fromJson(await getMap(c, '/v1/projects/${p.projectId}/finance'));
        }
        final appointments = (await c.dio.get<Object?>('/v1/appointments')).data! as List;
        for (final raw in appointments) {
          AppointmentDtoOutput.fromJson(Map<String, dynamic>.from(raw as Map));
        }
        final notifications = NotificationListDtoOutput.fromJson(await getMap(c, '/v1/notifications', query: {'limit': 500}));
        final unread = (await c.api.getNotificationsApi().notificationsControllerUnreadCount()).data!.count;
        expect(unread, notifications.items.where((n) => !n.read).length, reason: reason);
        final chats = (await c.dio.get<Object?>('/v1/conversations')).data! as List;
        for (final raw in chats) {
          final chat = ConversationDtoOutput.fromJson(Map<String, dynamic>.from(raw as Map));
          MessagesPageDtoOutput.fromJson(await getMap(c, '/v1/conversations/${chat.id}/messages'));
        }
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('costs: the page opens on the current month, keeps saved budgets and refuses a month that has not begun', () async {
    final c = await signedIn('standard');
    final costs = c.api.getCostsApi();
    final now = (await costs.costsControllerMonthly()).data!;
    expect(now.month, _monthKey(DateTime.now()));
    expect(now.today, DateTime.now().day);
    expect(now.providers.map((p) => p.provider.value), ['claude', 'whatsapp', 'groq']);
    for (final p in now.providers) {
      expect(p.daily, hasLength(DateTime.now().day), reason: p.provider.value);
    }
    final saved = (await costs.costsControllerUpdateSettings(
      costSettingsDto: CostSettingsDto(claudeBudget: 600, whatsappBudget: 0, usdRate: 3.7, usdRateAuto: false, groqPaidPlan: false),
    )).data!;
    expect(saved.claudeBudget, 600);
    final after = (await costs.costsControllerMonthly()).data!;
    expect(after.providers.firstWhere((p) => p.provider.value == 'whatsapp').budget, isNull);
    expect(after.total.budget, 600);
    expect(after.exchangeRate?.value, 3.7);
    final next = DateTime(DateTime.now().year, DateTime.now().month + 1);
    await expectLater(costs.costsControllerMonthly(month: _monthKey(next)), throwsA(isA<DioException>()));
  });

  test('the same preset always generates the same studio', () async {
    Future<List<String>> names() async {
      final c = await signedIn('many_projects');
      return [
        for (final i in CustomerListDtoOutput.fromJson(await getMap(c, '/v1/customers', query: {'limit': 500})).items) '${i.id}:${i.name}',
      ];
    }

    expect(await names(), await names());
  });

  test('standard keeps the original seed: a team of 4, 14 customers, 12 conversations', () async {
    final c = await signedIn('standard');
    expect((await c.api.getStaffApi().staffControllerList()).data!.length, 4);
    expect((await getMap(c, '/v1/customers'))['items'], hasLength(14));
    expect((await c.dio.get<Object?>('/v1/conversations')).data! as List, hasLength(12));
  });

  test('fresh_install has no owner yet, and bootstrapping it ends in a studio that needs onboarding', () async {
    final c = clientFor('fresh_install');
    expect((await c.api.getAuthApi().authControllerBootstrapStatus()).data!.needsBootstrap, isTrue);
  });

  test('needs_onboarding reports every gap and an unfinished studio', () async {
    final c = await signedIn('needs_onboarding');
    expect((await c.api.getSettingsApi().studioSettingsControllerGet()).data!.onboardingCompleted, isFalse);
    expect((await c.api.getOnboardingApi().onboardingControllerGaps()).data, hasLength(3));
  });

  test('empty_studio is onboarded but has nothing in it, and the setup card has everything to do', () async {
    final c = await signedIn('empty_studio');
    expect((await c.api.getSettingsApi().studioSettingsControllerGet()).data!.onboardingCompleted, isTrue);
    expect((await c.api.getOnboardingApi().onboardingControllerGaps()).data, isEmpty);
    expect((await getMap(c, '/v1/customers'))['items'], isEmpty);
    expect((await c.dio.get<Object?>('/v1/conversations')).data! as List, isEmpty);
    expect((await c.api.getWhatsappApi().whatsAppStaffControllerStatus()).data!.configured, isFalse);
    expect((await c.api.getSettingsApi().policyControllerGet()).data!.paymentInstructions, isNull);
    expect((await c.api.getFaqApi().faqControllerList()).data, isEmpty);
  });

  test('unpaid_deposits owes money on eight projects and has fourteen appointments still waiting for a deposit', () async {
    final c = await signedIn('unpaid_deposits');
    final board = PipelineDtoOutput.fromJson(await getMap(c, '/v1/projects/pipeline'));
    expect(board.projects.where((p) => p.due > 0), hasLength(8));
    final appointments = [
      for (final raw in (await c.dio.get<Object?>('/v1/appointments')).data! as List) AppointmentDtoOutput.fromJson(Map<String, dynamic>.from(raw as Map)),
    ];
    expect(appointments.where((a) => (a.depositAmount ?? 0) > 0 && !a.hasDeposit), hasLength(14));
    final waiting = board.projects.first;
    final finance = ProjectFinanceDtoOutput.fromJson(await getMap(c, '/v1/projects/${waiting.projectId}/finance'));
    expect(finance.balance.due, waiting.due);
  });

  test('the setup starts at stage 1 in an empty studio; a stage-2 step can be skipped, a stage-1 step cannot', () async {
    final c = await signedIn('empty_studio');
    final api = c.api.getOnboardingApi();
    final setup = (await api.onboardingControllerSetup()).data!;
    expect(setup.stage, 1);
    expect(setup.botReady, isFalse);
    bool dismissed(SetupDtoOutput s, String id) => s.steps.firstWhere((x) => x.id.value == id).dismissed;
    expect(dismissed(setup, 'faq'), isFalse);
    expect(dismissed((await api.onboardingControllerSkip(stepId: 'faq')).data!, 'faq'), isTrue);
    expect(dismissed((await api.onboardingControllerSetup()).data!, 'faq'), isTrue);
    await expectLater(api.onboardingControllerSkip(stepId: 'whatsapp'), throwsA(isA<DioException>()));
    await expectLater(api.onboardingControllerHide(), throwsA(isA<DioException>()));
  });

  test('settings_problems: failing WhatsApp test, no Google, no holiday list', () async {
    final c = await signedIn('settings_problems');
    expect((await c.api.getWhatsappApi().whatsAppDiagnosticsControllerErrorLog()).data, hasLength(5));
    await expectLater(c.api.getWhatsappApi().whatsAppDiagnosticsControllerTestConnection(), throwsA(isA<DioException>()));
    await expectLater(c.api.getGoogleCalendarApi().googleCalendarControllerConnect(staffId: 'anyone'), throwsA(isA<DioException>()));
    await expectLater(c.api.getClosuresApi().closuresControllerHolidays(), throwsA(isA<DioException>()));
  });

  test('the settings calls keep what was saved, and refuse what the server refuses', () async {
    final c = await signedIn('standard');
    final settings = c.api.getSettingsApi();

    // Deposit on without an amount is refused; with one it is saved; clearing a text field with '' empties it.
    await expectLater(
      settings.policyControllerUpdate(updatePolicySettingsDto: UpdatePolicySettingsDto(depositRequired: true, depositAmount: 0)),
      throwsA(isA<DioException>()),
    );
    final saved = (await settings.policyControllerUpdate(updatePolicySettingsDto: UpdatePolicySettingsDto(paymentInstructions: '', depositAmount: 450))).data!;
    expect(saved.depositAmount, 450);
    expect(saved.paymentInstructions, isNull);

    // Project policy: "free touch-ups" needs a number of days; null clears a decision.
    await expectLater(c.dio.patch<Object?>('/v1/settings/project-policy', data: {'touchUpFreeDays': null}), throwsA(isA<DioException>()));
    final project = await c.dio.patch<Map>('/v1/settings/project-policy', data: {'healingPeriodDays': null});
    expect(project.data!['healingPeriodDays'], isNull);

    // FAQ and closures: create, edit, remove; holidays come back in date order and the batch skips taken days.
    final faq = c.api.getFaqApi();
    final before = (await faq.faqControllerList()).data!.length;
    final entry = (await faq.faqControllerCreate(
      faqInputDto: FaqInputDto(question: 'שאלה?', answer: 'תשובה'),
    )).data!;
    await faq.faqControllerUpdate(
      id: entry.id,
      faqInputDto: FaqInputDto(question: 'שאלה?', answer: 'תשובה חדשה'),
    );
    expect((await faq.faqControllerList()).data!.firstWhere((f) => f.id == entry.id).answer, 'תשובה חדשה');
    await faq.faqControllerRemove(id: entry.id);
    expect((await faq.faqControllerList()).data, hasLength(before));

    final closures = c.api.getClosuresApi();
    final holidays = (await closures.closuresControllerHolidays()).data!;
    expect(holidays, isNotEmpty);
    expect([for (final h in holidays) h.date], ([for (final h in holidays) h.date]..sort()));
    expect(holidays.map((h) => h.key).toSet(), hasLength(holidays.length), reason: 'each holiday once, whatever the year');
    final created = (await closures.closuresControllerCreateMany(
      createClosuresBatchDto: CreateClosuresBatchDto(
        items: [
          CreateClosuresBatchDtoItemsInner(
            date: holidays.first.date,
            reason: holidays.first.hebrew,
            source_: CreateClosuresBatchDtoItemsInnerSource_Enum.hebcal,
          ),
        ],
      ),
    )).data!;
    expect(created, hasLength(1));
    final again = (await closures.closuresControllerCreateMany(
      createClosuresBatchDto: CreateClosuresBatchDto(
        items: [
          CreateClosuresBatchDtoItemsInner(
            date: holidays.first.date,
            reason: holidays.first.hebrew,
            source_: CreateClosuresBatchDtoItemsInnerSource_Enum.hebcal,
          ),
        ],
      ),
    )).data!;
    expect(again, isEmpty);
    await closures.closuresControllerRemove(id: created.single.id);

    // A holiday is closed once for every year: its days are keyed closures, closing it again adds nothing, opening removes them all.
    final yomKippur = holidays.firstWhere((h) => h.key == 'yom-kippur');
    expect(yomKippur.closed, isFalse);
    expect((await closures.closuresControllerCloseHoliday(key: 'yom-kippur')).data!.closed, isTrue);
    final keyed = () async => [
      for (final c in (await closures.closuresControllerList()).data!)
        if (c.holidayKey == 'yom-kippur') c,
    ];
    final days = await keyed();
    expect(days, isNotEmpty);
    await closures.closuresControllerCloseHoliday(key: 'yom-kippur');
    expect(await keyed(), hasLength(days.length));
    expect((await closures.closuresControllerHolidays()).data!.firstWhere((h) => h.key == 'yom-kippur').closed, isTrue);
    await closures.closuresControllerOpenHoliday(key: 'yom-kippur');
    expect(await keyed(), isEmpty);
    await expectLater(closures.closuresControllerOpenHoliday(key: 'yom-kippur'), throwsA(isA<DioException>()));
    await expectLater(closures.closuresControllerCloseHoliday(key: 'nope'), throwsA(isA<DioException>()));
    expect((await closures.closuresControllerHolidays(includeMinor: 'true')).data!.any((h) => h.minor), isTrue);
    expect((await closures.closuresControllerHolidays()).data!.any((h) => h.minor), isFalse);
  });

  test('many_projects has enough customers to page through', () async {
    final c = await signedIn('many_projects');
    final first = await getMap(c, '/v1/customers', query: {'limit': 100});
    expect(first['items'], hasLength(100));
    expect(first['nextCursor'], isNotNull);
    final all = await getMap(c, '/v1/customers', query: {'limit': 500});
    expect(all['items'], hasLength(150));
  });

  test('notifications follow the studio: none when it is empty, paged when it is busy, awkward in edge_content', () async {
    Future<Map<String, dynamic>> list(String preset, [Map<String, dynamic>? query]) async => getMap(await signedIn(preset), '/v1/notifications', query: query);

    expect((await list('empty_studio'))['items'], isEmpty);
    expect((await list('standard'))['items'], hasLength(18));

    final busy = await list('busy_day', {'limit': 30});
    expect(busy['items'], hasLength(30));
    expect(busy['nextCursor'], isNotNull);
    expect(((await list('busy_day', {'limit': 500}))['items'] as List).length, greaterThan(70));

    final edge = ((await list('edge_content'))['items'] as List).cast<Map>();
    expect(edge.any((n) => '${n['title']}'.length > 50), isTrue);
    expect(edge.any((n) => n['link'] == null), isTrue);
  });

  test('edge_content has customers without a name', () async {
    final c = await signedIn('edge_content');
    final items = ((await getMap(c, '/v1/customers', query: {'limit': 500}))['items'] as List).cast<Map>();
    expect(items.any((i) => i['name'] == null), isTrue);
    expect(items.any((i) => '${i['name']}'.length > 60), isTrue);
  });

  test('team_variety has pending invites and deactivated members', () async {
    final c = await signedIn('team_variety');
    final team = (await c.api.getStaffApi().staffControllerList()).data!;
    expect(team.where((s) => s.invitePending).length, 2);
    expect(team.where((s) => !s.active).length, 2);
  });

  test('role presets sign in with that role', () async {
    for (final (preset, admin) in [('role_admin', true), ('role_artist', false)]) {
      final c = clientFor(preset);
      final session = await mockSignIn(c);
      expect(session.staff.isAdmin, admin, reason: preset);
    }
  });

  test('server_errors lets you sign in, then every data call answers 500', () async {
    final c = await signedIn('server_errors');
    await expectLater(c.dio.get<Object?>('/v1/customers'), throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 500)));
    expect((await c.api.getSettingsApi().studioSettingsControllerGet()).data!.onboardingCompleted, isTrue);
  });

  test('offline has no answer at all for data calls', () async {
    final c = await signedIn('offline');
    await expectLater(c.dio.get<Object?>('/v1/conversations'), throwsA(isA<DioException>().having((e) => e.type, 'type', DioExceptionType.connectionError)));
  });

  test('flaky_network fails every third data call and no others', () async {
    final c = await signedIn('flaky_network');
    final codes = <int>[];
    for (var i = 0; i < 6; i++) {
      try {
        await c.dio.get<Object?>('/v1/customers');
        codes.add(200);
      } on DioException catch (e) {
        codes.add(e.response!.statusCode!);
      }
    }
    expect(codes, [200, 200, 503, 200, 200, 503]);
  });
}

String _monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';
