import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/notifications/state/notifications_state.dart';
import 'package:companion/features/notifications/widgets/notification_desk.dart';
import 'package:companion/features/notifications/widgets/notification_widgets.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'notifications_support.dart';

Finder row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(NotificationRow));

Future<void> tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(AppTopBar), matching: find.text(label)),
  );
  await settleNotifications(tester);
}

Future<void> openRowMenu(WidgetTester tester, String title) async {
  await tester.tap(
    find.descendant(
      of: row(title),
      matching: find.bySemanticsLabel('פעולות להתראה'),
    ),
  );
  await settleNotifications(tester);
}

/// What was deleted goes to the server only once "undo" is no longer offered.
Future<void> undoIsOver(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await settleNotifications(tester);
}

void main() {
  group('the list', () {
    testWidgets(
      'shows the tabs with their unread counts and the newest notification first',
      (tester) async {
        await pumpNotifications(tester, mockNotificationsRepository());
        expect(
          find.descendant(of: find.byType(AppTopBar), matching: find.text('8')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: find.byType(AppTopBar), matching: find.text('5')),
          findsOneWidget,
          reason: 'whatsapp tab',
        );
        expect(
          find.descendant(of: find.byType(AppTopBar), matching: find.text('3')),
          findsOneWidget,
          reason: 'system tab',
        );
        expect(row('דנה לוי'), findsOneWidget);
        expect(find.text('מחכה להצעת מחיר'), findsOneWidget);
        expect(find.text('היום'), findsOneWidget);
        expect(find.text('אתמול'), findsOneWidget);
      },
    );

    testWidgets('rows are compact: none is taller than a title and two message lines, and a short one is 64 and its hairline', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository());
      final heights = [for (final e in find.byType(NotificationRow).evaluate()) tester.getSize(find.byWidget(e.widget)).height];
      expect(heights, isNotEmpty);
      expect(heights.reduce((a, b) => a < b ? a : b), lessThanOrEqualTo(65));
      expect(heights.reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(96));
    });

    testWidgets(
      'the WhatsApp tab keeps only customers\' messages and the system tab only the rest',
      (tester) async {
        await pumpNotifications(tester, mockNotificationsRepository());
        await tapTab(tester, 'וואטסאפ');
        expect(row('דנה לוי'), findsOneWidget);
        expect(row('עדכון תור'), findsNothing);
        await tapTab(tester, 'מערכת');
        expect(row('עדכון תור'), findsWidgets);
        expect(row('דנה לוי'), findsNothing);
      },
    );

    testWidgets(
      'a long list loads the next page when its end comes into view',
      (tester) async {
        final p = await pumpNotifications(
          tester,
          mockNotificationsRepository(preset: 'busy_day'),
        );
        expect(
          p.container.read(notificationListProvider).value!.items.length,
          30,
        );
        final list = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axis == Axis.vertical,
            )
            .first;
        await tester.drag(list, const Offset(0, -20000));
        await settleNotifications(tester);
        expect(
          p.container.read(notificationListProvider).value!.items.length,
          greaterThan(30),
        );
      },
    );
  });

  group('on a computer', () {
    const desktop = Size(1440, 900);

    List<String> onPage(WidgetTester tester) => [
      for (final (_, items) in tester.widget<NotificationDays>(find.byType(NotificationDays)).groups) ...items.map((n) => n.id),
    ];

    testWidgets('the table is in pages that fit the window, and the next page goes on where the first stopped', (tester) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository(preset: 'busy_day'), size: desktop);
      expectPageFits(tester);
      final loaded = [for (final n in p.container.read(notificationListProvider).value!.items) n.id];
      final first = onPage(tester);
      expect(first, loaded.take(first.length));

      await nextPage(tester);
      await settleNotifications(tester);
      expectPageFits(tester);
      final second = onPage(tester);
      expect(second, loaded.skip(first.length).take(second.length), reason: 'no notification is skipped and none is on two pages');
      // A table that is not as high as its rows were counted reports it in a debug build.
      expect(tester.takeException(), isNull);
    });

    testWidgets('the last loaded page brings the next notifications, and the pager grows', (tester) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository(preset: 'busy_day'), size: desktop);
      expect(p.container.read(notificationListProvider).value!.items.length, 30);
      final pages = pagerOf(tester).pages;
      expect(pagerOf(tester).more, isTrue);

      await tester.tap(find.descendant(of: find.byType(AppPager), matching: find.text('$pages')));
      await settleNotifications(tester);
      expect(p.container.read(notificationListProvider).value!.items.length, greaterThan(30));
      expect(pagerOf(tester).pages, greaterThan(pages));
      expectPageFits(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('another tab starts from its first page', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository(preset: 'busy_day'), size: desktop);
      await nextPage(tester);
      await settleNotifications(tester);
      expect(pagerOf(tester).page, 1);
      await tapTab(tester, 'מערכת');
      expect(pagerOf(tester).page, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a short list has no pager', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository(), size: const Size(1440, 1400));
      expect(find.byType(NotificationDays), findsOneWidget);
      expect(pagerShown(tester), isFalse);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(AppCard)).height, lessThan(1200), reason: 'the card ends with its last line');
    });

    Finder line(String title) => find.ancestor(of: find.text(title), matching: find.byType(AppContextMenu));

    testWidgets('a line is marked and deleted by its buttons, and opened from its right click', (tester) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository(), size: desktop);
      Finder action(String title, String label) => find.descendant(of: line(title), matching: find.bySemanticsLabel(label));

      await tester.tap(action('דנה לוי', 'סימון כנקראה'));
      await settleNotifications(tester);
      expect(action('דנה לוי', 'סימון כנקראה'), findsNothing);
      expect(p.location, '/', reason: 'the button on the line does not open it');

      await tester.tap(action('דנה לוי', 'מחיקה'));
      await settleNotifications(tester);
      expect(line('דנה לוי'), findsNothing);
      await undoIsOver(tester);
      expect(line('דנה לוי'), findsNothing);

      await tester.tap(line('יוסי כהן'), buttons: kSecondaryButton);
      await settleNotifications(tester);
      expect(find.text('סימון כנקראה'), findsOneWidget);
      expect(find.text('מחיקה'), findsOneWidget);
      await tester.tap(find.text('פתיחה'));
      await settleNotifications(tester);
      expect(p.location, startsWith('/chats/'));
    });

    for (final width in [1024.0, 1100.0, 1440.0, 1920.0]) {
      for (final preset in ['edge_content', 'busy_day']) {
        testWidgets('the page holds at ${width.round()} wide ($preset)', (tester) async {
          await pumpNotifications(tester, mockNotificationsRepository(preset: preset), size: Size(width, 700));
          expect(find.byType(NotificationDays), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a notification without a title says its words in the title\'s place, and one that leads nowhere has nothing to open', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository(preset: 'edge_content'), size: const Size(1440, 1400));
      expect(tester.getRect(find.text('הודעה בלי כותרת')).right, tester.getRect(find.text('קישור שלא קיים באפליקציה')).right);
      await tester.tap(line('קישור שלא קיים באפליקציה'), buttons: kSecondaryButton);
      await settleNotifications(tester);
      expect(find.text('פתיחה'), findsNothing);
      expect(find.text('מחיקה'), findsOneWidget);
    });

    testWidgets('the mouse over words that were cut shows all of them', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository(preset: 'edge_content'), size: desktop);
      expect(find.byWidgetPredicate((w) => w is Tooltip && (w.message ?? '').endsWith('בשבוע הבא.')), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Tooltip && w.message == 'הודעה קצרה'), findsNothing);
    });

    testWidgets('a customer on the blacklist is inked black', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository(), size: desktop, customers: mockCustomersRepository());
      bool black(String title) => tester.widget<AppAvatar>(find.descendant(of: line(title), matching: find.byType(AppAvatar))).blackened;
      expect(black('יוסי כהן'), isTrue);
      expect(black('דנה לוי'), isFalse);
    });

    testWidgets('while it loads the card holds one spinner, and a failure stands in the card', (tester) async {
      final repo = FlakyNotificationsRepository(mockNotificationsRepository())..hold = Completer<void>();
      await pumpNotifications(tester, repo, size: desktop);
      expect(find.byType(AppLoading), findsOneWidget);
      expect(tester.takeException(), isNull);
      repo.failure = AppError.network;
      repo.hold!.complete();
      await settleNotifications(tester);
      expect(find.descendant(of: find.byType(AppCard), matching: find.text('אין חיבור לשרת. בדקו את החיבור ונסו שוב.')), findsOneWidget);
    });

    testWidgets('without a connection the saved list stays, under a notice that asks again', (tester) async {
      final repo = FlakyNotificationsRepository(mockNotificationsRepository());
      final p = await pumpNotifications(tester, repo, size: desktop);
      repo.failure = AppError.network;
      await p.container.read(notificationListProvider.notifier).refresh();
      await settleNotifications(tester);
      expect(find.text('אין חיבור. מציגים התראות שמורות.'), findsOneWidget);
      expect(find.byType(NotificationDays), findsOneWidget);
      repo.failure = null;
      await tester.tap(find.text('ניסיון חוזר'));
      await settleNotifications(tester);
      expect(find.text('אין חיבור. מציגים התראות שמורות.'), findsNothing);
    });
  });

  group('opening a notification', () {
    testWidgets('a customer\'s message reads it and opens the conversation', (
      tester,
    ) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository());
      await tester.tap(row('דנה לוי'));
      await settleNotifications(tester);
      expect(
        p.location,
        '/chats/c1',
        reason: 'the server\'s /conversations/c1 is the app\'s /chats/c1',
      );
      // The conversation opens on top of the list: back returns to the notifications, it does not replace them.
      p.router.pop();
      await settleNotifications(tester);
      expect(p.location, '/', reason: 'back from the conversation shows the notifications again');
      expect(row('דנה לוי'), findsOneWidget);
      p.router.go('/');
      await settleNotifications(tester);
      expect(find.descendant(of: find.byType(AppTopBar), matching: find.text('7')), findsOneWidget, reason: 'the all tab counts one fewer');
    });

    testWidgets('a link to a page the app has opens it', (tester) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository());
      await tester.tap(row('סוכן ה-AI הופעל'));
      await settleNotifications(tester);
      expect(p.location, '/settings/customer-bot');
    });

    testWidgets('reading fails quietly: the page still opens', (tester) async {
      final repo = FlakyNotificationsRepository(mockNotificationsRepository())
        ..actionFailure = AppError.network;
      final p = await pumpNotifications(tester, repo);
      await tester.tap(row('דנה לוי'));
      await settleNotifications(tester);
      expect(p.location, '/chats/c1');
    });
  });

  group('actions', () {
    testWidgets('the row menu marks one as read', (tester) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository());
      await openRowMenu(tester, 'דנה לוי');
      expect(find.text('פתיחת השיחה'), findsOneWidget);
      await tester.tap(find.text('סימון כנקראה'));
      await settleNotifications(tester);
      expect(find.descendant(of: find.byType(AppTopBar), matching: find.text('7')), findsOneWidget, reason: 'the all tab counts one fewer');
      expect(p.location, '/');
    });

    testWidgets('the row menu deletes one for everyone', (tester) async {
      await pumpNotifications(tester, mockNotificationsRepository());
      await openRowMenu(tester, 'יוסי כהן');
      await tester.tap(find.text('מחיקה'));
      await settleNotifications(tester);
      expect(row('יוסי כהן'), findsNothing);
      expect(find.text('ההתראה נמחקה'), findsOneWidget);
      await undoIsOver(tester);
      expect(row('יוסי כהן'), findsNothing);
    });

    testWidgets('a deleted one comes back to its place with "undo", and nothing is deleted on the server', (tester) async {
      final p = await pumpNotifications(tester, mockNotificationsRepository());
      final before = [for (final n in p.container.read(notificationListProvider).value!.items) n.id];
      await openRowMenu(tester, 'יוסי כהן');
      await tester.tap(find.text('מחיקה'));
      await settleNotifications(tester);
      // The page asks the server again meanwhile: it stays away.
      unawaited(p.container.read(notificationListProvider.notifier).refresh());
      await settleNotifications(tester);
      expect(row('יוסי כהן'), findsNothing);
      await tester.tap(find.text('ביטול'));
      await undoIsOver(tester);
      expect([for (final n in p.container.read(notificationListProvider).value!.items) n.id], before);
      unawaited(p.container.read(notificationListProvider.notifier).refresh());
      await settleNotifications(tester);
      expect(row('יוסי כהן'), findsOneWidget);
    });

    testWidgets('a read notification has no "mark as read" in its menu', (
      tester,
    ) async {
      await pumpNotifications(tester, mockNotificationsRepository());
      await tapTab(tester, 'מערכת');
      final read = find.text('סוכן ה-AI הופעל');
      await tester.ensureVisible(read);
      await openRowMenu(tester, 'סוכן ה-AI הופעל');
      expect(find.text('סימון כנקראה'), findsNothing);
      expect(find.text('מחיקה'), findsOneWidget);
    });

    testWidgets(
      'mark all as read clears the numbers, but only for the open tab',
      (tester) async {
        await pumpNotifications(tester, mockNotificationsRepository());
        await tapTab(tester, 'וואטסאפ');
        await tester.tap(find.bySemanticsLabel('סימון הכל כנקרא'));
        await settleNotifications(tester);
        expect(find.text('הכל סומן כנקרא'), findsOneWidget);
        await tester.pump(const Duration(seconds: 5)); // the toast covers the tabs until it leaves
        await tapTab(tester, 'הכל');
        expect(
          find.descendant(of: find.byType(AppTopBar), matching: find.text('3')),
          findsNWidgets(2),
          reason: 'the 3 system ones are still unread',
        );
      },
    );

    testWidgets(
      'delete all asks first, and then empties the tab for everyone',
      (tester) async {
        final p = await pumpNotifications(
          tester,
          mockNotificationsRepository(),
        );
        await tester.tap(find.bySemanticsLabel('עוד פעולות'));
        await settleNotifications(tester);
        await tester.tap(find.text('מחיקת כל ההתראות'));
        await settleNotifications(tester);
        expect(find.text('למחוק כל ההתראות?'), findsOneWidget);
        await tester.tap(find.text('ביטול'));
        await settleNotifications(tester);
        expect(
          p.container.read(notificationListProvider).value!.items,
          isNotEmpty,
        );

        await tester.tap(find.bySemanticsLabel('עוד פעולות'));
        await settleNotifications(tester);
        await tester.tap(find.text('מחיקת כל ההתראות'));
        await settleNotifications(tester);
        await tester.tap(find.widgetWithText(AppButton, 'מחיקה'));
        await settleNotifications(tester);
        expect(find.text('אין התראות'), findsOneWidget);
        expect(find.byType(CountBadge), findsNothing, reason: 'nothing unread, no counts');
      },
    );

    testWidgets('a failed action puts the row back and says why', (
      tester,
    ) async {
      final repo = FlakyNotificationsRepository(mockNotificationsRepository())
        ..actionFailure = const AppError(
          code: 'server_error',
          message: 'השרת נתקל בבעיה.',
          status: 500,
        );
      await pumpNotifications(tester, repo);
      await openRowMenu(tester, 'יוסי כהן');
      await tester.tap(find.text('מחיקה'));
      await undoIsOver(tester);
      expect(row('יוסי כהן'), findsOneWidget);
      expect(find.text('השרת נתקל בבעיה.'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('loading shows one spinner', (tester) async {
      final repo = FlakyNotificationsRepository(mockNotificationsRepository())
        ..hold = Completer<void>();
      await pumpNotifications(tester, repo);
      expect(find.byType(AppLoading), findsOneWidget);
      expect(find.byType(NotificationRow), findsNothing);
    });

    testWidgets(
      'an empty studio shows the empty state, and no tab has a count',
      (tester) async {
        await pumpNotifications(
          tester,
          mockNotificationsRepository(preset: 'empty_studio'),
        );
        expect(find.text('אין התראות'), findsOneWidget);
        expect(find.byType(CountBadge), findsNothing, reason: 'nothing unread, no counts');
        await tapTab(tester, 'וואטסאפ');
        expect(find.text('אין הודעות וואטסאפ חדשות'), findsOneWidget);
      },
    );

    testWidgets(
      'a server error on the first load offers a retry, and the retry recovers',
      (tester) async {
        final repo = FlakyNotificationsRepository(mockNotificationsRepository())
          ..failure = const AppError(
            code: 'server_error',
            message: 'x',
            status: 500,
          );
        await pumpNotifications(tester, repo);
        expect(find.text('לא הצלחנו לטעון את ההתראות'), findsOneWidget);
        repo.failure = null;
        await tester.tap(find.text('ניסיון חוזר'));
        await settleNotifications(tester);
        expect(row('דנה לוי'), findsOneWidget);
      },
    );

    testWidgets('no connection on the first load says so', (tester) async {
      final repo = FlakyNotificationsRepository(mockNotificationsRepository())
        ..failure = AppError.network;
      await pumpNotifications(tester, repo);
      expect(
        find.text('אין חיבור לשרת. בדקו את החיבור ונסו שוב.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'losing the connection after a load keeps the list and shows the offline bar',
      (tester) async {
        final repo = FlakyNotificationsRepository(
          mockNotificationsRepository(),
        );
        final p = await pumpNotifications(tester, repo);
        repo.failure = AppError.network;
        await p.container.read(notificationListProvider.notifier).refresh();
        await settleNotifications(tester);
        expect(find.text('אין חיבור. מציגים התראות שמורות.'), findsOneWidget);
        expect(row('דנה לוי'), findsOneWidget);

        repo.failure = null;
        await tester.tap(find.text('ניסיון חוזר'));
        await settleNotifications(tester);
        expect(find.text('אין חיבור. מציגים התראות שמורות.'), findsNothing);
      },
    );

    testWidgets(
      'edge content: a very long sender and message, no title and an unknown link do not break the rows',
      (tester) async {
        final p = await pumpNotifications(
          tester,
          mockNotificationsRepository(preset: 'edge_content'),
        );
        expect(tester.takeException(), isNull);
        final list = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axis == Axis.vertical,
            )
            .first;
        await tester.drag(list, const Offset(0, -3000));
        await settleNotifications(tester);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('קישור שלא קיים באפליקציה'));
        await settleNotifications(tester);
        expect(p.location, '/', reason: 'an unknown link goes nowhere');
      },
    );
  });
}
