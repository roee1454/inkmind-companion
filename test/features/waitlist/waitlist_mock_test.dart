import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/waitlist/data/waitlist_models.dart';
import 'package:companion/features/waitlist/data/waitlist_repository.dart';
import 'package:companion/features/waitlist/logic/waitlist_format.dart';

WaitlistRepository mockRepository() => WaitlistRepository(
  ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero),
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the offline server serves a waitlist over several days, with what each entry links to', () async {
    final entries = await mockRepository().list();
    final days = waitlistByDay(entries);
    expect(days.length, greaterThan(2));
    expect(days.every((d) => d.day != null), isTrue);

    final offered = entries.singleWhere((e) => e.status == WaitlistStatus.offered);
    expect(offered.offeredStart, isNotNull);
    expect(offered.conversationId, isNotNull);
    expect(offered.projectTitle, isNotNull);
    // An entry that would move an appointment carries that appointment's time from the calendar.
    expect(offered.currentAppointmentId, isNotNull);
    expect(offered.currentAppointmentStart, isNotNull);

    // Hours are asked for on the day itself.
    for (final e in entries.where((e) => e.window != null)) {
      expect(e.window!.days, [waitlistDay(e)!.weekday % 7]);
    }
    expect(entries.any((e) => e.conversationId == null && e.projectId == null), isTrue);
  });

  test('an entry taken off stays off, and taking it off twice is refused', () async {
    final repo = mockRepository();
    final before = await repo.list();
    await repo.remove(before.first.id);
    final after = await repo.list();
    expect(after.length, before.length - 1);
    expect(after.any((e) => e.id == before.first.id), isFalse);
    await expectLater(repo.remove(before.first.id), throwsA(isA<AppError>().having((e) => e.code, 'code', 'waitlist_entry_not_found')));
  });
}
