import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/waitlist/data/waitlist_models.dart';
import 'package:companion/features/waitlist/data/waitlist_repository.dart';
import 'package:companion/features/waitlist/logic/waitlist_format.dart';
import 'package:companion/features/waitlist/screens/waitlist_screen.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FakeWaitlistRepository implements WaitlistRepository {
  FakeWaitlistRepository(this.entries);

  final List<WaitlistEntry> entries;

  /// The next load fails with this.
  AppError? failWith;

  @override
  Future<List<WaitlistEntry>> list() async {
    final error = failWith;
    if (error != null) {
      failWith = null;
      throw error;
    }
    return [...entries];
  }
}

final _joined = DateTime(2026, 12, 12, 9, 30);

WaitlistEntry offeredEntry() => WaitlistEntry(
  id: 'w1',
  customerId: 'u1',
  customerName: 'נועה לוי',
  place: 1,
  status: WaitlistStatus.offered,
  artistName: 'מאיה',
  wantedStart: DateTime(2026, 12, 16, 10),
  currentAppointmentStart: DateTime(2026, 12, 23, 14),
  offeredStart: DateTime(2026, 12, 16, 10),
  joinedAt: _joined,
);

WaitlistEntry windowEntry() => WaitlistEntry(
  id: 'w2',
  customerId: 'u2',
  customerName: 'דן כהן',
  place: 2,
  status: WaitlistStatus.watching,
  window: const WaitlistWindow(days: [0, 2, 4], from: '10:00', to: '16:00'),
  joinedAt: _joined,
);

Future<void> pumpWaitlist(
  WidgetTester tester,
  FakeWaitlistRepository repo,
) async {
  tester.view.physicalSize = const Size(390, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [waitlistRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: '/waitlist',
    routes: [
      GoRoute(path: '/waitlist', builder: (_, _) => const WaitlistScreen()),
      GoRoute(
        path: '/customers/:id',
        builder: (_, s) => Text('customer ${s.pathParameters['id']}'),
      ),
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
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('the words', () {
    test('days are named from Sunday, and all seven read as every day', () {
      expect(waitlistDays([4, 0, 2]), 'ראשון, שלישי, חמישי');
      expect(waitlistDays([0, 1, 2, 3, 4, 5, 6]), 'כל יום');
    });

    test('a person with an appointment prefers the earlier slot', () {
      expect(
        waitlistWants(offeredEntry()),
        allOf(contains('מעדיף/ה את'), contains('יש תור ב־')),
      );
    });

    test('a person without one waits for days and hours', () {
      expect(waitlistWants(windowEntry()), 'ראשון, שלישי, חמישי · 10:00–16:00');
    });

    test('joining time is day, month and clock', () {
      expect(waitlistJoined(_joined), '12.12 · 09:30');
    });
  });

  group('the list', () {
    testWidgets('shows each person in line order with what they wait for', (
      tester,
    ) async {
      await pumpWaitlist(
        tester,
        FakeWaitlistRepository([offeredEntry(), windowEntry()]),
      );
      expect(find.text('נועה לוי'), findsOneWidget);
      expect(find.text('דן כהן'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.textContaining('עם מאיה'), findsOneWidget);
      expect(find.textContaining('מעדיף/ה את'), findsOneWidget);
      expect(find.text('ראשון, שלישי, חמישי · 10:00–16:00'), findsOneWidget);
      expect(find.textContaining('נכנס/ה ב־12.12'), findsNWidgets(2));
    });

    testWidgets('marks only the person who was offered a place', (
      tester,
    ) async {
      await pumpWaitlist(
        tester,
        FakeWaitlistRepository([offeredEntry(), windowEntry()]),
      );
      expect(find.textContaining('הוצע מקום:'), findsOneWidget);
    });

    testWidgets('says so when nobody waits', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([]));
      expect(find.text('אין אף אחד ברשימת ההמתנה'), findsOneWidget);
    });

    testWidgets('a customer opens their page', (tester) async {
      await pumpWaitlist(tester, FakeWaitlistRepository([windowEntry()]));
      await tester.tap(find.text('דן כהן'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('customer u2'), findsOneWidget);
    });

    testWidgets('a failed load shows the retry, and retrying loads the list', (
      tester,
    ) async {
      final repo = FakeWaitlistRepository([windowEntry()])
        ..failWith = AppError.network;
      await pumpWaitlist(tester, repo);
      expect(find.text('לא הצלחנו לטעון את רשימת ההמתנה'), findsOneWidget);
      await tester.tap(find.text('ניסיון חוזר'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('דן כהן'), findsOneWidget);
    });
  });
}
