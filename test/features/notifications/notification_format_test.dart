import 'package:companion/features/notifications/data/notification_models.dart';
import 'package:companion/features/notifications/logic/notification_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 11, 15, 0);
  AppNotification at(DateTime t) => AppNotification(
    id: '${t.millisecondsSinceEpoch}',
    title: 't',
    message: 'm',
    type: NotificationType.info,
    kind: NotificationKind.system,
    read: false,
    createdAt: t,
  );

  test('the time is relative at first, then a clock, then a date', () {
    expect(
      notificationTime(now.subtract(const Duration(seconds: 20)), now),
      'עכשיו',
    );
    expect(
      notificationTime(now.subtract(const Duration(minutes: 1)), now),
      'לפני דקה',
    );
    expect(
      notificationTime(now.subtract(const Duration(minutes: 12)), now),
      'לפני 12 דקות',
    );
    expect(notificationTime(DateTime(2026, 12, 11, 9, 5), now), '09:05');
    expect(
      notificationTime(DateTime(2026, 12, 10, 18, 30), now),
      'אתמול 18:30',
    );
    expect(
      notificationTime(DateTime(2026, 12, 1, 8, 0), now),
      '1.12.2026 08:00',
    );
  });

  test('beside the name of its day a time does not say the day again', () {
    expect(notificationTimeInDay(now.subtract(const Duration(minutes: 12)), now), 'לפני 12 דקות');
    expect(notificationTimeInDay(DateTime(2026, 12, 11, 9, 5), now), '09:05');
    expect(notificationTimeInDay(DateTime(2026, 12, 10, 18, 30), now), '18:30');
    expect(notificationTimeInDay(DateTime(2026, 12, 7, 18, 30), now), '7.12 · 18:30');
    expect(notificationTimeInDay(DateTime(2025, 12, 1, 8), now), '1.12.2025\n08:00');
  });

  test('the conversation behind a link', () {
    expect(conversationOf('/conversations/c1'), 'c1');
    expect(conversationOf('/chats/c1?from=x'), 'c1');
    expect(conversationOf('/calendar'), isNull);
    expect(conversationOf(null), isNull);
  });

  test('rows fall into today, yesterday, the week and earlier', () {
    expect(dayGroupOf(DateTime(2026, 12, 11, 0, 1), now), DayGroup.today);
    expect(dayGroupOf(DateTime(2026, 12, 10, 23, 59), now), DayGroup.yesterday);
    expect(dayGroupOf(DateTime(2026, 12, 6), now), DayGroup.week);
    expect(dayGroupOf(DateTime(2026, 12, 4), now), DayGroup.earlier);
  });

  test(
    'grouping keeps the order and starts a section only when the day changes',
    () {
      final groups = groupByDay([
        at(DateTime(2026, 12, 11, 14)),
        at(DateTime(2026, 12, 11, 9)),
        at(DateTime(2026, 12, 10, 9)),
        at(DateTime(2026, 11, 1)),
      ], now);
      expect(
        [for (final g in groups) (g.$1, g.$2.length)],
        [(DayGroup.today, 2), (DayGroup.yesterday, 1), (DayGroup.earlier, 1)],
      );
    },
  );

  group('a link is a server route, and becomes an app page only when the app has it', () {
    test('conversations are chats', () {
      expect(appRouteForLink('/conversations/c12'), '/chats/c12');
      expect(appRouteForLink('/conversations'), '/chats');
    });
    test(
      'the bot settings live at /settings/customer-bot, also for old links',
      () {
        expect(appRouteForLink('/settings/ai'), '/settings/customer-bot');
        expect(appRouteForLink('/settings/bot'), '/settings/customer-bot');
        expect(
          appRouteForLink('/settings/customer-bot'),
          '/settings/customer-bot',
        );
      },
    );
    test('known pages are kept, with their query', () {
      expect(appRouteForLink('/calendar'), '/calendar');
      expect(appRouteForLink('/settings/calendar'), '/settings/calendar');
      expect(appRouteForLink('/customers/cust-1?tab=1'), '/customers/cust-1');
    });
    test(
      'nothing to open for empty, foreign or unknown links, or the page itself',
      () {
        expect(appRouteForLink(null), isNull);
        expect(appRouteForLink('  '), isNull);
        expect(appRouteForLink('https://example.com/x'), isNull);
        expect(appRouteForLink('/not-a-page'), isNull);
        expect(appRouteForLink('/notifications'), isNull);
      },
    );
  });

  test('the summary under the title', () {
    expect(unreadSummary(0), 'הכל נקרא');
    expect(unreadSummary(1), 'אחת שלא נקראה');
    expect(unreadSummary(5), '5 שלא נקראו');
  });
}
