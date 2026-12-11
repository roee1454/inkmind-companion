import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/auth/auth_repository.dart';
import 'package:companion/core/errors/app_error.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ApiClient offline() => ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero),
  );

  test('offline mode signs in with the demo code and serves the owner profile', () async {
    final auth = AuthRepository(offline().api);
    final session = await auth.verifyCode(email: 'roee@inkmindtattoos.com', code: MockApiAdapter.demoCode);
    expect(session.staff.name, 'רואי חיילי');
  });

  test('a wrong code surfaces as a mapped AppError, like the real server', () async {
    final auth = AuthRepository(offline().api);
    await expectLater(
      auth.verifyCode(email: 'roee@inkmindtattoos.com', code: '000000'),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'invalid_code')),
    );
  });

  test('the bootstrap status reports an already set-up studio', () async {
    final res = offline().api.getAuthApi();
    expect(res.authControllerBootstrapStatus().then((r) => r.data!.needsBootstrap), completion(isFalse));
  });

  test('a route nobody scripted answers 501 mock_not_implemented', () async {
    final res = offline().dio.get<dynamic>('/v1/reports/revenue');
    await expectLater(res, throwsA(predicate((e) => e.toString().contains('501'))));
  });

  test('the seeded studio has an owner, a team, a portfolio and connected calendars', () async {
    final api = offline().api;
    final team = (await api.getStaffApi().staffControllerList()).data!;
    expect(team.length, 4);
    expect(team.where((s) => s.role.name == 'owner').single.name, 'רואי חיילי');
    expect((await api.getSettingsApi().studioSettingsControllerGet()).data!.onboardingCompleted, isTrue);
    expect((await api.getOnboardingApi().onboardingControllerGaps()).data, isEmpty);
    expect((await api.getGoogleCalendarApi().googleCalendarControllerConnections()).data!.length, 3);
  });
}
