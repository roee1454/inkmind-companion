import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/notifications/data/notification_models.dart';
import 'package:companion/features/notifications/data/notifications_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  NotificationsRepository repo({String preset = 'standard'}) =>
      NotificationsRepository(
        ApiClient(
          config: const AppConfig(
            apiBaseUrl: 'http://unused',
            useMockApi: true,
          ),
          session: const NoSession(),
          adapter: MockApiAdapter(latency: Duration.zero, presetId: preset),
        ).api,
      );

  group('notifications against the offline server', () {
    test('lists everything newest first, with the server\'s fields', () async {
      final page = await repo().list();
      expect(page.items.length, 18);
      expect(page.nextCursor, isNull);
      expect(page.items.first.title, 'דנה לוי');
      expect(page.items.first.kind, NotificationKind.whatsapp);
      expect(page.items.first.link, '/conversations/c1');
      expect(page.items.first.read, isFalse);
      final times = [for (final n in page.items) n.createdAt];
      expect([...times]..sort((a, b) => b.compareTo(a)), times);
      expect(page.items.map((n) => n.type).toSet(), {
        NotificationType.info,
        NotificationType.success,
        NotificationType.warning,
        NotificationType.error,
      });
    });

    test('filters by kind', () async {
      final r = repo();
      final whatsapp = await r.list(kind: NotificationKind.whatsapp);
      final system = await r.list(kind: NotificationKind.system);
      expect(whatsapp.items.every((n) => n.isWhatsApp), isTrue);
      expect(system.items.any((n) => n.isWhatsApp), isFalse);
      expect(whatsapp.items.length + system.items.length, 18);
    });

    test('pages with a cursor and never repeats a row', () async {
      final r = repo();
      final first = await r.list(limit: 10);
      expect(first.items.length, 10);
      expect(first.nextCursor, '10');
      final second = await r.list(limit: 10, cursor: first.nextCursor);
      expect(second.items.length, 8);
      expect(second.nextCursor, isNull);
      expect({
        ...first.items.map((n) => n.id),
        ...second.items.map((n) => n.id),
      }, hasLength(18));
    });

    test('counts the unread, in total and per kind', () async {
      final r = repo();
      expect(await r.unreadCount(), 8);
      expect(await r.unreadCount(kind: NotificationKind.whatsapp), 5);
      expect(await r.unreadCount(kind: NotificationKind.system), 3);
    });

    test('marks some as read by id, and says how many changed', () async {
      final r = repo();
      expect(
        await r.markRead(const NotificationSelector.ids(['n-1', 'n-2', 'n-9'])),
        2,
        reason: 'n-9 was already read',
      );
      expect(await r.unreadCount(), 6);
      expect(
        (await r.list()).items.firstWhere((n) => n.id == 'n-1').read,
        isTrue,
      );
    });

    test('marks a whole kind as read, then everything', () async {
      final r = repo();
      expect(
        await r.markRead(
          const NotificationSelector.kind(NotificationKind.whatsapp),
        ),
        5,
      );
      expect(await r.unreadCount(kind: NotificationKind.whatsapp), 0);
      expect(await r.unreadCount(), 3);
      expect(await r.markRead(const NotificationSelector.everything()), 3);
      expect(await r.unreadCount(), 0);
    });

    test('deletes by id, by kind and everything', () async {
      final r = repo();
      expect(await r.delete(const NotificationSelector.ids(['n-1'])), 1);
      expect((await r.list()).items.length, 17);
      expect(
        await r.delete(
          const NotificationSelector.kind(NotificationKind.system),
        ),
        9,
      );
      expect((await r.list()).items.every((n) => n.isWhatsApp), isTrue);
      await r.delete(const NotificationSelector.everything());
      expect((await r.list()).items, isEmpty);
      expect(await r.unreadCount(), 0);
    });

    test('an empty studio has no notifications', () async {
      final r = repo(preset: 'empty_studio');
      expect((await r.list()).items, isEmpty);
      expect(await r.unreadCount(), 0);
    });

    test(
      'a busy day has more than a page, and the unread count matches the list',
      () async {
        final r = repo(preset: 'busy_day');
        final first = await r.list();
        expect(first.nextCursor, isNotNull);
        final all = await r.list(limit: 500);
        expect(await r.unreadCount(), all.items.where((n) => !n.read).length);
      },
    );

    test(
      'the offline preset never answers, the server_errors preset answers 500',
      () async {
        await expectLater(
          repo(preset: 'offline').list(),
          throwsA(isA<AppError>().having((e) => e.code, 'code', 'network')),
        );
        await expectLater(
          repo(preset: 'server_errors').list(),
          throwsA(isA<AppError>().having((e) => e.status, 'status', 500)),
        );
      },
    );
  });
}
