import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/features/waitlist/data/waitlist_models.dart';
import 'package:companion/features/waitlist/data/waitlist_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the offline server serves the waitlist in line order', () async {
    final repo = WaitlistRepository(
      ApiClient(
        config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
        session: const NoSession(),
        adapter: MockApiAdapter(latency: Duration.zero),
      ),
    );
    final entries = await repo.list();
    expect(entries.map((e) => e.place), [1, 2, 3]);
    expect(entries.first.status, WaitlistStatus.offered);
    expect(entries.first.offeredStart, isNotNull);
  });
}
