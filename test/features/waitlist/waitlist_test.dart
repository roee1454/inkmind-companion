import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/customers/data/customer_models.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:companion/features/waitlist/data/waitlist_models.dart';
import 'package:companion/features/waitlist/data/waitlist_repository.dart';
import 'package:companion/features/waitlist/logic/waitlist_format.dart';
import 'package:companion/features/waitlist/screens/waitlist_screen.dart';
import 'package:companion/features/waitlist/state/waitlist_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';

class FakeWaitlistRepository implements WaitlistRepository {
  FakeWaitlistRepository(this.entries);

  final List<WaitlistEntry> entries;
  final List<String> removed = [];

  /// The next load, or the next removal, fails with this.
  AppError? failWith;

  void _failOnce() {
    final error = failWith;
    if (error == null) return;
    failWith = null;
    throw error;
  }

  @override
  Future<List<WaitlistEntry>> list() async {
    _failOnce();
    return [...entries];
  }

  @override
  Future<void> remove(String id) async {
    _failOnce();
    removed.add(id);
    entries.removeWhere((e) => e.id == id);
  }
}

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

DateTime _in(int days, [int hour = 0, int minute = 0]) {
  final t = _today();
  return DateTime(t.year, t.month, t.day + days, hour, minute);
}

String _dm(DateTime d) => '${d.day}.${d.month}';

/// Offered a place tomorrow at 11:00, earlier than her appointment in a week; everything about her is linked.
WaitlistEntry noa() => WaitlistEntry(
  id: 'w1',
  customerId: 'u1',
  customerName: 'נועה לוי',
  customerPhone: '0541112233',
  conversationId: 'c1',
  place: 1,
  status: WaitlistStatus.offered,
  artistId: 's1',
  artistName: 'מאיה כהן',
  wantedStart: _in(1, 11),
  currentAppointmentId: 'a1',
  currentAppointmentStart: _in(7, 14),
  projectId: 'p1',
  projectTitle: 'פרח על הכתף',
  offeredStart: _in(1, 11),
  joinedAt: _in(-9, 9, 30),
);

/// Waits for hours tomorrow, with any artist, and joined after Noa.
WaitlistEntry dan() => WaitlistEntry(
  id: 'w2',
  customerId: 'u2',
  customerName: 'דן כהן',
  place: 2,
  status: WaitlistStatus.watching,
  wantedStart: _in(1, 10),
  window: WaitlistWindow(days: [_in(1).weekday % 7], from: '10:00', to: '16:00'),
  joinedAt: _in(-2, 9),
);

/// Waits for hours in four days, with another artist.
WaitlistEntry tamar() => WaitlistEntry(
  id: 'w3',
  customerId: 'u3',
  customerName: 'תמר רז',
  place: 1,
  status: WaitlistStatus.watching,
  artistId: 's2',
  artistName: 'יובל אברהם',
  wantedStart: _in(4, 12),
  window: WaitlistWindow(days: [_in(4).weekday % 7], from: '12:00', to: '19:00'),
  joinedAt: _in(-1, 9),
);

/// When a person waits, in the entry beside the list, where the hours are kept on one line.
Finder _when(int days, String from, String to) => find.text('${waitlistDate(_in(days))} · $from\u00A0עד\u00A0$to');

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpWaitlist(WidgetTester tester, FakeWaitlistRepository repo, {Size size = const Size(390, 1000), String? blacklisted}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      waitlistRepositoryProvider.overrideWithValue(repo),
      if (blacklisted != null)
        blacklistOfProvider(blacklisted).overrideWithValue(const CustomerBlacklist(reason: BlacklistReason.noShow)),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: '/waitlist',
    routes: [
      GoRoute(path: '/waitlist', builder: (_, _) => const WaitlistScreen()),
      GoRoute(path: '/customers/:id', builder: (_, s) => Text('customer ${s.pathParameters['id']}')),
      GoRoute(path: '/chats/:id', builder: (_, s) => Text('chat ${s.pathParameters['id']}')),
      GoRoute(path: '/projects/:id', builder: (_, s) => Text('project ${s.pathParameters['id']}')),
      GoRoute(path: '/calendar', builder: (_, _) => const Text('calendar')),
      GoRoute(
        path: '/from',
        builder: (_, _) => Consumer(
          builder: (context, ref, _) => GestureDetector(
            onTap: () {
              pickWaitlistEntry(ref, 'w3');
              context.go('/waitlist');
            },
            child: const Text('to tamar'),
          ),
        ),
      ),
      GoRoute(path: '/team', builder: (_, s) => Text('team ${s.uri.queryParameters['member']}')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  await settle(tester);
}

void main() {
  group('the words', () {
    test('days are short letters from Sunday, and all seven read as every day', () {
      expect(waitlistDays([2]), 'יום ג׳');
      expect(waitlistDays([4, 0, 2]), 'ימי א׳, ג׳, ה׳');
      expect(waitlistDays([0, 1, 2, 3, 4, 5, 6]), 'כל יום');
    });

    test('a row is one line: the hours and the first name of the artist', () {
      expect(waitlistLine(noa()), '11:00 · מאיה');
      expect(waitlistLine(dan()), '10:00 עד 16:00 · כל מקעקע');
    });

    test('an entry with no date names its days in the line', () {
      final e = WaitlistEntry(
        id: 'w9',
        customerId: 'u9',
        place: 1,
        status: WaitlistStatus.watching,
        window: const WaitlistWindow(days: [0, 2], from: '10:00', to: '16:00'),
        joinedAt: _in(-1),
      );
      expect(waitlistLine(e), 'ימי א׳, ג׳ · 10:00 עד 16:00 · כל מקעקע');
      expect(waitlistWhen(e), 'ימי א׳, ג׳ · 10:00 עד 16:00');
    });

    test('the heading of a day names today and tomorrow', () {
      final now = DateTime(2026, 12, 23, 15);
      expect(waitlistDayTitle(DateTime(2026, 12, 23), now), 'היום · יום רביעי 23.12');
      expect(waitlistDayTitle(DateTime(2026, 12, 24), now), 'מחר · יום חמישי 24.12');
      expect(waitlistDayTitle(DateTime(2026, 12, 27), now), 'יום ראשון 27.12');
      expect(waitlistDayTitle(null, now), 'בלי תאריך');
    });

    test('what an entry waits for, in full, and since when', () {
      final e = WaitlistEntry(
        id: 'w9',
        customerId: 'u9',
        place: 1,
        status: WaitlistStatus.watching,
        wantedStart: DateTime(2026, 12, 24, 11),
        window: const WaitlistWindow(days: [4], from: '11:00', to: '15:00'),
        joinedAt: DateTime(2026, 12, 17, 9, 30),
      );
      expect(waitlistWhen(e), 'יום חמישי 24.12 · 11:00 עד 15:00');
      expect(waitlistSince(e.joinedAt), '17.12');
    });
  });

  group('the order', () {
    test('days run from the nearest, each a line of its own by who joined first, and no date is last', () {
      final noDate = WaitlistEntry(id: 'w9', customerId: 'u9', place: 1, status: WaitlistStatus.watching, joinedAt: _in(-20));
      final days = waitlistByDay([tamar(), noDate, dan(), noa()]);
      expect([for (final d in days) d.day], [_in(1), _in(4), null]);
      expect([for (final e in days.first.entries) e.id], ['w1', 'w2']);
      expect(days.last.entries.single.id, 'w9');
    });
  });

  group('the search', () {
    test('finds by name, artist, piece and date', () {
      expect(waitlistMatches(noa(), 'נועה'), isTrue);
      expect(waitlistMatches(noa(), 'מאיה'), isTrue);
      expect(waitlistMatches(noa(), 'פרח'), isTrue);
      expect(waitlistMatches(noa(), _dm(_in(1))), isTrue);
      expect(waitlistMatches(noa(), 'יובל'), isFalse);
      expect(waitlistMatches(noa(), '  '), isTrue);
    });

    test('finds a phone by its digits, however it is typed', () {
      expect(waitlistMatches(noa(), '054-111'), isTrue);
      expect(waitlistMatches(noa(), '1112233'), isTrue);
      expect(waitlistMatches(noa(), '0549'), isFalse);
      expect(waitlistMatches(dan(), '054'), isFalse);
    });
  });

  group('the list', () {
    testWidgets('groups the people by the day they wait for, a name and one line each', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([tamar(), dan(), noa()]));
      expect(find.text(waitlistDayTitle(_in(1), DateTime.now())), findsOneWidget);
      expect(find.text(waitlistDayTitle(_in(4), DateTime.now())), findsOneWidget);
      expect(find.text('11:00 · מאיה'), findsOneWidget);
      expect(find.text('10:00 עד 16:00 · כל מקעקע'), findsOneWidget);
      expect(find.text('12:00 עד 19:00 · יובל'), findsOneWidget);
      // Tomorrow's line: Noa joined before Dan.
      expect(tester.getTopLeft(find.text('נועה לוי')).dy, lessThan(tester.getTopLeft(find.text('דן כהן')).dy));
      expect(tester.getTopLeft(find.text('דן כהן')).dy, lessThan(tester.getTopLeft(find.text('תמר רז')).dy));
    });

    testWidgets('marks only the person who was offered a place', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), dan()]));
      expect(find.widgetWithText(StatusBadge, 'הוצע מקום'), findsOneWidget);
    });

    testWidgets('the filter keeps those who were offered a place, or those still waiting', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), dan(), tamar()]));
      // The bar draws its words apart from what takes the tap, which lies at the same spot.
      Future<void> tapTab(String label) =>
          tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text(label)), warnIfMissed: false);
      await tapTab('הוצע מקום');
      await settle(tester);
      expect(find.text('נועה לוי'), findsOneWidget);
      expect(find.text('דן כהן'), findsNothing);
      await tapTab('ממתינים');
      await settle(tester);
      expect(find.text('נועה לוי'), findsNothing);
      expect(find.text('דן כהן'), findsOneWidget);
      expect(find.text('תמר רז'), findsOneWidget);
    });

    testWidgets('the search narrows the list as it is typed, and says so when nothing fits', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), dan(), tamar()]));
      await tester.tap(find.bySemanticsLabel('חיפוש'));
      await settle(tester);
      await tester.enterText(find.byType(EditableText), 'יובל');
      await settle(tester);
      expect(find.text('תמר רז'), findsOneWidget);
      expect(find.text('נועה לוי'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'אין כזה');
      await settle(tester);
      expect(find.text('לא נמצאו תוצאות'), findsOneWidget);
      await tester.tap(find.text('ניקוי החיפוש'));
      await settle(tester);
      expect(find.text('נועה לוי'), findsOneWidget);
    });

    testWidgets('the artist filter shows one artist\'s line, with those who wait for anyone', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), dan(), tamar()]));
      await tester.tap(find.bySemanticsLabel('סינון לפי מקעקע/ת'));
      await settle(tester);
      await tester.tap(find.text('יובל אברהם'));
      await settle(tester);
      expect(find.text('תמר רז'), findsOneWidget);
      expect(find.text('דן כהן'), findsOneWidget);
      expect(find.text('נועה לוי'), findsNothing);
    });

    testWidgets('says so when nobody waits', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([]));
      expect(find.text('אין אף אחד ברשימת ההמתנה'), findsOneWidget);
    });

    testWidgets('a failed load shows the retry, and retrying loads the list', (tester) async {
      final repo = FakeWaitlistRepository([dan()])..failWith = AppError.network;
      await pumpWaitlist(tester, repo);
      expect(find.text('לא הצלחנו לטעון את רשימת ההמתנה'), findsOneWidget);
      await tester.tap(find.text('ניסיון חוזר'));
      await settle(tester);
      expect(find.text('דן כהן'), findsOneWidget);
    });
  });

  group('an entry on a phone', () {
    Future<void> open(WidgetTester tester, FakeWaitlistRepository repo, String name) async {
      await pumpWaitlist(tester, repo);
      await tester.tap(find.text(name));
      await settle(tester);
    }

    testWidgets('opens with its facts and a link to everything it relates to', (tester) async {
      await open(tester, FakeWaitlistRepository([noa(), dan()]), 'נועה לוי');
      // She waits for the very time she was offered, so it is said once.
      expect(find.text('${waitlistDate(_in(1))} · 11:00'), findsOneWidget);
      expect(find.text('מתי'), findsNothing);
      expect(find.text('מאיה כהן'), findsOneWidget);
      expect(find.text(_dm(_in(-9))), findsOneWidget);
      expect(find.text('054-111-2233'), findsOneWidget);
      expect(find.text('שיחה'), findsOneWidget);
      expect(find.text('לקוח'), findsOneWidget);
      expect(find.text('התור ב־${_dm(_in(7))}'), findsOneWidget);
      expect(find.text('פרח על הכתף'), findsOneWidget);
      expect(find.text('היומן ב־${_dm(_in(1))}'), findsOneWidget);
    });

    testWidgets('shows only the links an entry has', (tester) async {
      await open(tester, FakeWaitlistRepository([noa(), dan()]), 'דן כהן');
      expect(find.text('לקוח'), findsOneWidget);
      expect(find.text('היומן ב־${_dm(_in(1))}'), findsOneWidget);
      expect(find.text('שיחה'), findsNothing);
      expect(find.textContaining('התור'), findsNothing);
    });

    testWidgets('the customer link closes the entry and opens the customer', (tester) async {
      await open(tester, FakeWaitlistRepository([noa()]), 'נועה לוי');
      await tester.tap(find.text('לקוח'));
      await settle(tester);
      expect(find.text('customer u1'), findsOneWidget);
    });

    testWidgets('the conversation link opens the conversation', (tester) async {
      await open(tester, FakeWaitlistRepository([noa()]), 'נועה לוי');
      await tester.tap(find.text('שיחה'));
      await settle(tester);
      expect(find.text('chat c1'), findsOneWidget);
    });

    testWidgets('the piece link opens the project', (tester) async {
      await open(tester, FakeWaitlistRepository([noa()]), 'נועה לוי');
      await tester.tap(find.text('פרח על הכתף'));
      await settle(tester);
      expect(find.text('project p1'), findsOneWidget);
    });

    testWidgets('the calendar link opens the calendar', (tester) async {
      await open(tester, FakeWaitlistRepository([noa()]), 'נועה לוי');
      await tester.tap(find.text('היומן ב־${_dm(_in(1))}'));
      await settle(tester);
      expect(find.text('calendar'), findsOneWidget);
    });

    testWidgets('taking a person off asks first, then the entry leaves the list', (tester) async {
      final repo = FakeWaitlistRepository([noa(), dan()]);
      await open(tester, repo, 'נועה לוי');
      await tester.tap(find.text('הוצאה מהרשימה'));
      await settle(tester);
      expect(find.text('להוציא את נועה לוי מהרשימה?'), findsOneWidget);
      expect(find.textContaining('המקום שהוצע יעבור לבא בתור'), findsOneWidget);
      expect(repo.removed, isEmpty);
      await tester.tap(find.text('הוצאה'));
      await settle(tester);
      expect(repo.removed, ['w1']);
      expect(find.text('נועה לוי כבר לא ברשימת ההמתנה'), findsOneWidget);
      expect(find.text('נועה לוי'), findsNothing);
      expect(find.text('דן כהן'), findsOneWidget);
      // The toast leaves by its own timer.
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
    });

    testWidgets('backing out of the question takes nobody off', (tester) async {
      final repo = FakeWaitlistRepository([noa()]);
      await open(tester, repo, 'נועה לוי');
      await tester.tap(find.text('הוצאה מהרשימה'));
      await settle(tester);
      await tester.tap(find.text('ביטול'));
      await settle(tester);
      expect(repo.removed, isEmpty);
      expect(find.text('לקוח'), findsOneWidget);
    });

    testWidgets('a refusal keeps the entry and says why', (tester) async {
      final repo = FakeWaitlistRepository([noa()]);
      await open(tester, repo, 'נועה לוי');
      repo.failWith = const AppError(code: 'waitlist_entry_not_waiting', message: 'הלקוח כבר לא ברשימת ההמתנה.');
      await tester.tap(find.text('הוצאה מהרשימה'));
      await settle(tester);
      await tester.tap(find.text('הוצאה'));
      await settle(tester);
      expect(find.text('הלקוח כבר לא ברשימת ההמתנה.'), findsOneWidget);
      expect(find.text('לקוח'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
    });
  });

  group('on a computer', () {
    const desk = Size(1440, 900);

    testWidgets('the first person is open beside the list, and a row opens another', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([tamar(), dan(), noa()]), size: desk);
      // Noa is first in tomorrow's line: her facts stand beside the list.
      expect(find.text('מאיה כהן'), findsOneWidget);
      expect(find.text('פרח על הכתף'), findsOneWidget);
      await tester.tap(find.text('תמר רז'));
      await settle(tester);
      expect(_when(4, '12:00', '19:00'), findsOneWidget);
      expect(find.text('פרח על הכתף'), findsNothing);
    });

    testWidgets('the conversation is the button at the top of the entry', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa()]), size: desk);
      await tester.tap(find.widgetWithText(AppButton, 'שיחה'));
      await settle(tester);
      expect(find.text('chat c1'), findsOneWidget);
    });

    testWidgets('coming back from a link finds the search as it was left, in the field and in the list', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), tamar()]), size: desk);
      await tester.tap(find.bySemanticsLabel('חיפוש'));
      await settle(tester);
      await tester.enterText(find.byType(EditableText), 'תמר');
      await settle(tester);
      final router = GoRouter.of(tester.element(find.byType(WaitlistScreen)));
      router.go('/customers/u3');
      await settle(tester);
      expect(find.text('customer u3'), findsOneWidget);
      router.go('/waitlist');
      await settle(tester);
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, 'תמר');
      expect(find.text('נועה לוי'), findsNothing);
    });

    testWidgets('a link to one person opens them, whatever was searched before', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), tamar()]), size: desk);
      final scope = ProviderScope.containerOf(tester.element(find.byType(WaitlistScreen)));
      scope.read(waitlistQueryProvider.notifier).set('נועה');
      final router = GoRouter.of(tester.element(find.byType(WaitlistScreen)));
      router.go('/from');
      await settle(tester);
      await tester.tap(find.text('to tamar'));
      await settle(tester);
      expect(find.text('נועה לוי'), findsOneWidget);
      expect(_when(4, '12:00', '19:00'), findsOneWidget);
    });

    testWidgets('the artist is a link to the team', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa()]), size: desk);
      await tester.tap(find.text('מאיה כהן'));
      await settle(tester);
      expect(find.text('team s1'), findsOneWidget);
    });

    testWidgets('taking the open person off shows the next one', (tester) async {
      final repo = FakeWaitlistRepository([noa(), dan()]);
      await pumpWaitlist(tester, repo, size: desk);
      await tester.tap(find.text('הוצאה מהרשימה'));
      await settle(tester);
      await tester.tap(find.text('הוצאה'));
      await settle(tester);
      expect(repo.removed, ['w1']);
      expect(find.text('נועה לוי כבר לא ברשימת ההמתנה'), findsOneWidget);
      expect(_when(1, '10:00', '16:00'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
    });

    testWidgets('a long list turns in pages that fit the window, and a new search starts at the first', (tester) async {
      WaitlistEntry nth(int i) => WaitlistEntry(
        id: 'n$i',
        customerId: 'u$i',
        customerName: 'לקוח $i',
        place: i,
        status: WaitlistStatus.watching,
        wantedStart: _in(i < 20 ? 1 : 2, 12),
        joinedAt: _in(-60 + i),
      );
      await pumpWaitlist(tester, FakeWaitlistRepository([for (var i = 0; i < 30; i++) nth(i)]), size: desk);
      expectPageFits(tester);
      final tomorrow = waitlistDayTitle(_in(1), DateTime.now());
      expect(find.text(tomorrow), findsOneWidget);
      await nextPage(tester);
      await settle(tester);
      expectPageFits(tester);
      // The day goes on: its heading is said again, with the length of its whole line.
      expect(find.text(tomorrow), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(pagerOf(tester).page, 1);
      // Following a link and coming back finds the page that was open.
      final router = GoRouter.of(tester.element(find.byType(WaitlistScreen)));
      router.go('/customers/u3');
      await settle(tester);
      router.go('/waitlist');
      await settle(tester);
      expect(pagerOf(tester).page, 1);
      await tester.tap(find.bySemanticsLabel('חיפוש'));
      await settle(tester);
      await tester.enterText(find.byType(EditableText), 'לקוח');
      await settle(tester);
      expect(pagerOf(tester).page, 0);
      expectPageFits(tester);
    });

    testWidgets('the artist filter is a dropdown, with no chips', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), tamar()]), size: desk);
      expect(find.text('כל המקעקעים'), findsOneWidget);
      expect(find.bySemanticsLabel('סינון לפי מקעקע/ת'), findsNothing);
    });

    testWidgets('the artist filter stays above the list when nobody fits it', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), tamar()]), size: desk);
      ProviderScope.containerOf(tester.element(find.byType(WaitlistScreen))).read(waitlistFilterProvider.notifier).set(WaitlistFilter.offered);
      await settle(tester);
      await tester.tap(find.byType(AppDropdown<String>));
      await settle(tester);
      await tester.tap(find.text('יובל אברהם').last);
      await settle(tester);
      expect(find.text('אין מי שמתאים לסינון'), findsOneWidget);
      expect(find.byType(AppDropdown<String>), findsOneWidget);
      expect(find.text('כאן ייפתח מי שתבחרו מהרשימה'), findsOneWidget);
    });

    testWidgets('with nobody waiting there is one card, with nothing to search or filter', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([]), size: desk);
      expect(find.text('אין אף אחד ברשימת ההמתנה'), findsOneWidget);
      expect(find.byType(AppCard), findsOneWidget);
      expect(find.text('הוצע מקום'), findsNothing);
      expect(find.bySemanticsLabel('חיפוש'), findsNothing);
    });

    testWidgets('a blacklisted customer is said in a word, in the list and beside it', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), dan()]), size: desk, blacklisted: 'u1');
      expect(find.text('מושחר'), findsNWidgets(2));
      await tester.tap(find.text('דן כהן'));
      await settle(tester);
      expect(find.text('מושחר'), findsOneWidget);
    });

    testWidgets('a person somebody else took off meanwhile leaves the page too', (tester) async {
      final repo = FakeWaitlistRepository([noa(), dan()]);
      await pumpWaitlist(tester, repo, size: desk);
      repo.entries.removeAt(0);
      repo.failWith = const AppError(code: 'waitlist_entry_not_found', message: 'הרשומה ברשימת ההמתנה לא נמצאה.');
      await tester.tap(find.text('הוצאה מהרשימה'));
      await settle(tester);
      await tester.tap(find.text('הוצאה'));
      await settle(tester);
      expect(find.text('הרשומה ברשימת ההמתנה לא נמצאה.'), findsOneWidget);
      expect(find.text('נועה לוי'), findsNothing);
      expect(_when(1, '10:00', '16:00'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
    });

    testWidgets('a right click offers what a person has', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([noa(), dan()]), size: desk);
      Future<void> rightClick(String name) async {
        await tester.tap(find.widgetWithText(AppListRow, name), buttons: kSecondaryButton);
        await settle(tester);
      }

      await rightClick('דן כהן');
      expect(find.text('כרטיס הלקוח'), findsOneWidget);
      expect(find.text('פתיחת השיחה'), findsNothing);
      expect(find.text('העתקת הטלפון'), findsNothing);
      await tester.tap(find.text('פתיחה'));
      await settle(tester);
      expect(_when(1, '10:00', '16:00'), findsOneWidget);
      await rightClick('נועה לוי');
      expect(find.text('העתקת הטלפון'), findsOneWidget);
      await tester.tap(find.text('פתיחת השיחה'));
      await settle(tester);
      expect(find.text('chat c1'), findsOneWidget);
    });

    testWidgets('long names fit every window, in the list and in the open entry', (tester) async {
      final long = WaitlistEntry(
        id: 'w9',
        customerId: 'u9',
        customerName: 'Alexandria Montgomery-Featherstonehaugh-Smythe',
        customerPhone: '+447700900123',
        conversationId: 'c9',
        place: 1,
        status: WaitlistStatus.offered,
        artistId: 's9',
        artistName: 'Jean-Baptiste בן־שושן אברמוביץ׳',
        wantedStart: _in(1, 10),
        window: WaitlistWindow(days: [_in(1).weekday % 7], from: '10:00', to: '14:00'),
        offeredStart: _in(1, 12, 15),
        projectId: 'p9',
        projectTitle: 'Fine line botanical sleeve · שרוול בוטני עדין עם פרחי שדה',
        joinedAt: _in(-40),
      );
      for (final size in const [Size(1024, 700), Size(1100, 700), Size(1440, 900), Size(1920, 1080)]) {
        await pumpWaitlist(tester, FakeWaitlistRepository([long, noa(), dan(), tamar()]), size: size, blacklisted: 'u9');
        expect(tester.takeException(), isNull, reason: '$size');
        // When they can come and when they were offered to come are two facts here.
        expect(find.text('מתי'), findsOneWidget);
        expect(find.text('הוצע'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}
