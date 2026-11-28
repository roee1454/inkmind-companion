import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';

import 'fake_adapter.dart';

void main() {
  test('the generated client talks through our stack and decodes a response', () async {
    final adapter = FakeAdapter([
      (200, {'needsBootstrap': true}),
    ]);
    final client = ApiClient(config: const AppConfig(apiBaseUrl: 'http://test'), session: const NoSession(), adapter: adapter);

    final response = await client.api.getAuthApi().authControllerBootstrapStatus();

    expect(response.data?.needsBootstrap, isTrue);
    expect(adapter.requests.single.uri.toString(), 'http://test/v1/auth/bootstrap-status');
  });

  test('a problem response from the generated client surfaces as a DioException with the body', () async {
    final adapter = FakeAdapter([
      (409, {'code': 'already_bootstrapped', 'detail': 'כבר קיים חשבון מנהל.', 'status': 409}),
    ]);
    final client = ApiClient(config: const AppConfig(apiBaseUrl: 'http://test'), session: const NoSession(), adapter: adapter);

    await expectLater(
      client.api.getAuthApi().authControllerBootstrapStatus(),
      throwsA(predicate((e) => e.toString().contains('409'))),
    );
  });
}
