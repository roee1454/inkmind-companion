import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import '../support/mock_sign_in.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ApiClient offline() => ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero),
  );

  test('offline mode signs in through Google\'s exchange and serves the owner profile', () async {
    final session = await mockSignIn(offline());
    expect(session.staff.name, 'רואי חיילי');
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

  test('a saved bot setting is what the next read returns, and the rest stays', () async {
    final client = offline();
    final settings = client.api.getSettingsApi();
    final before = (await settings.customerBotSettingsControllerGet()).data!;
    expect(before.botContext, isNotEmpty);
    await client.dio.patch<Object?>(
      '/v1/settings/customer-bot',
      data: {
        'botContext': '  חניה ברחוב.\n',
        'botTexts': {'holdExpired': 'המועד שוחרר.'},
      },
    );
    final after = (await settings.customerBotSettingsControllerGet()).data!;
    expect(after.botContext, 'חניה ברחוב.');
    expect(after.holdHours, before.holdHours);
    final texts = after.toJson()['botTexts'] as Map;
    expect(texts['holdExpired'], 'המועד שוחרר.');
    expect(texts.length, (before.toJson()['botTexts'] as Map).length);
  });
}
