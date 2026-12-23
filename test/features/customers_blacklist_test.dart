import 'dart:async';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/features/bot_cards/data/bot_cards_repository.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/modals/calendar_sheet_frame.dart' show showCalSheet;
import 'package:companion/features/calendar/modals/calendar_sheets.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/customers/data/customer_models.dart';
import 'package:companion/features/customers/data/customers_repository.dart';
import 'package:companion/features/customers/modals/blacklist_modals.dart';
import 'package:companion/features/customers/screens/customer_card.dart';
import 'package:companion/features/customers/screens/customers_screen.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:companion/features/customers/widgets/blacklist_widgets.dart';
import 'package:companion/features/customers/widgets/customer_widgets.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/finders.dart';
import 'projects/projects_support.dart' show warmUp;

/// The offline server behind one client, with a member signed in (the list of marks is asked only then).
ProviderContainer signedIn() {
  final client = ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero),
  );
  return ProviderContainer(
    overrides: [apiClientProvider.overrideWithValue(client), sessionTokensProvider.overrideWithValue(TokenHolder()..accessToken = 'access-1')],
  );
}

/// Starts at [location]: the customers page, a customer's card, or `/probe`, which shows [probe] alone.
Future<ProviderContainer> pumpAt(WidgetTester tester, String location, {Widget? probe, ProviderContainer? container}) async {
  // A phone, a little wider than most: the test font is wider than Heebo, and a row's phone number would not fit 390.
  tester.view.physicalSize = const Size(480, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await warmUp(tester);
  final c = container ?? signedIn();
  addTearDown(c.dispose);
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(path: '/customers', builder: (_, _) => const Scaffold(body: CustomersScreen())),
      GoRoute(
        path: '/customers/:id',
        builder: (context, s) => Scaffold(body: CustomerCard(customerId: s.pathParameters['id']!, onBack: () => context.pop())),
      ),
      GoRoute(path: '/probe', builder: (_, _) => Scaffold(body: Center(child: probe))),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        routerConfig: router,
      ),
    ),
  );
  await settle(tester);
  return c;
}

/// The offline server answers on real timers and the screens move on the test clock: alternate the two.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A toast leaves by itself after a few seconds; a test that ends before that leaves its timer behind.
Future<void> letToastsGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pump(const Duration(seconds: 1));
}

/// The card reads the mark from the customer itself; the list of marks loads when something asks for it.
Future<void> loadMarks(WidgetTester tester, ProviderContainer c) async {
  c.read(blacklistProvider);
  await settle(tester);
}

/// The way to mark a customer waits at the end of their card, so it is scrolled to first.
Future<Finder> markButton(WidgetTester tester) async {
  final mark = button('סימון כלקוח מושחר');
  await tester.scrollUntilVisible(mark, 400, scrollable: find.byType(Scrollable).first);
  await settle(tester);
  return mark;
}

AppAvatar avatarIn(WidgetTester tester, Finder row) => tester.widget<AppAvatar>(find.descendant(of: row, matching: find.byType(AppAvatar)).first);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the customers list', () {
    testWidgets('a marked customer has an inked avatar and the word "מושחר" in place of the lifecycle', (tester) async {
      await pumpAt(tester, '/customers');
      expect(find.byType(BlacklistBadge), findsNWidgets(2));
      final marked = find.ancestor(of: find.text('יוסי כהן'), matching: find.byType(CustomerRow));
      expect(avatarIn(tester, marked).blackened, isTrue);
      expect(find.descendant(of: marked, matching: find.byType(WarningMark)), findsOneWidget);
      final plain = find.ancestor(of: find.text('דנה לוי'), matching: find.byType(CustomerRow));
      expect(avatarIn(tester, plain).blackened, isFalse);
      expect(find.descendant(of: plain, matching: find.byType(BlacklistBadge)), findsNothing);
    });

    testWidgets('the "מושחרים" tab counts them and lists what happened, the newest mark first', (tester) async {
      await pumpAt(tester, '/customers');
      // Eight filters do not fit a phone: the bar shows the chosen one, and the rest open from it.
      await tester.tap(find.byType(AppMenuPill));
      await settle(tester);
      await tester.tap(find.text('מושחרים · 2'));
      await settle(tester);
      final rows = tester.widgetList<BlacklistedCustomerRow>(find.byType(BlacklistedCustomerRow)).toList();
      expect(rows.map((r) => r.customer.id), ['cust-8', 'cust-2']);
      expect(find.text('הברזה מתור'), findsOneWidget);
      expect(find.text('לא הגיע לשני תורים בלי להודיע מראש'), findsOneWidget);
      expect(find.text('רואי חיילי'), findsOneWidget);
      expect(find.text('הבוט'), findsOneWidget);
      // Every row of this tab is marked, so the word is not repeated on each.
      expect(find.byType(BlacklistBadge), findsNothing);
    });

    testWidgets('with nobody on the list the tab explains what it is for', (tester) async {
      final c = await pumpAt(tester, '/customers');
      unawaited(c.read(blacklistProvider.notifier).clear('cust-2'));
      unawaited(c.read(blacklistProvider.notifier).clear('cust-8'));
      await settle(tester);
      c.read(customerFilterProvider.notifier).set(CustomerFilter.blacklisted);
      await settle(tester);
      expect(find.text('אין לקוחות מושחרים'), findsOneWidget);
      expect(find.byType(BlacklistedCustomerRow), findsNothing);
      await tester.tap(find.text('הצגת כל הלקוחות'));
      await settle(tester);
      expect(find.byType(CustomerRow), findsWidgets);
      expect(find.byType(BlacklistBadge), findsNothing);
    });
  });

  group('the customer card', () {
    testWidgets('marking asks what happened, and "another reason" needs a few words', (tester) async {
      final c = await pumpAt(tester, '/customers/cust-1');
      expect(find.byType(BlacklistBadge), findsNothing);
      await tester.tap(await markButton(tester));
      await settle(tester);
      expect(find.byType(BlacklistFormSheet), findsOneWidget);

      await tester.tap(button('סימון כמושחר'));
      await tester.pump();
      expect(find.text('בחרו מה קרה'), findsOneWidget);

      await tester.tap(find.text('סיבה אחרת'));
      await tester.pump();
      await tester.tap(button('סימון כמושחר'));
      await tester.pump();
      expect(find.text('כתבו בקצרה מה קרה'), findsOneWidget);
      expect(c.read(blacklistOfProvider('cust-1')), isNull);

      await tester.enterText(find.descendant(of: find.byType(BlacklistFormSheet), matching: find.byType(EditableText)), 'צילם את המקעקע בלי רשות');
      await tester.tap(button('סימון כמושחר'));
      await settle(tester);
      expect(find.byType(BlacklistFormSheet), findsNothing);
      expect(c.read(blacklistOfProvider('cust-1'))!.headline, 'צילם את המקעקע בלי רשות');
      // The card says it at once: the block, the badge by the name and the inked avatar.
      expect(find.byType(BlacklistBlock), findsOneWidget);
      expect(find.text('צילם את המקעקע בלי רשות'), findsOneWidget);
      expect(find.byType(BlacklistBadge), findsOneWidget);
      await letToastsGo(tester);
    });

    testWidgets('the block says what happened and who marked; taking the mark off asks first', (tester) async {
      final c = await pumpAt(tester, '/customers/cust-2');
      await loadMarks(tester, c);
      final block = find.byType(BlacklistBlock);
      expect(find.descendant(of: block, matching: find.text('הברזה מתור')), findsOneWidget);
      expect(find.descendant(of: block, matching: find.text('לא הגיע לשני תורים בלי להודיע מראש')), findsOneWidget);
      expect(find.descendant(of: block, matching: find.textContaining('על ידי רואי חיילי')), findsOneWidget);

      await tester.tap(find.descendant(of: block, matching: find.text('הסרה מהרשימה')));
      await settle(tester);
      expect(find.text('להסיר מרשימת המושחרים?'), findsOneWidget);
      expect(c.read(blacklistOfProvider('cust-2')), isNotNull, reason: 'nothing changes before the answer');

      await tester.tap(find.text('הסרה מהרשימה').last);
      await settle(tester);
      expect(c.read(blacklistOfProvider('cust-2')), isNull);
      expect(find.text('הברזה מתור'), findsNothing);
      expect(await markButton(tester), findsOneWidget);
      await letToastsGo(tester);
    });

    testWidgets('editing opens the form with the reason and the note as they are', (tester) async {
      final c = await pumpAt(tester, '/customers/cust-2');
      await tester.tap(find.descendant(of: find.byType(BlacklistBlock), matching: find.text('עריכת הסימון')));
      await settle(tester);
      expect(find.descendant(of: find.byType(BlacklistFormSheet), matching: find.text('עריכת הסימון')), findsOneWidget);
      final note = find.descendant(of: find.byType(BlacklistFormSheet), matching: find.byType(EditableText));
      expect(tester.widget<EditableText>(note).controller.text, 'לא הגיע לשני תורים בלי להודיע מראש');
      await tester.tap(find.text('התנהגות לא נעימה'));
      await tester.pump();
      await tester.tap(button('שמירת שינויים'));
      await settle(tester);
      final saved = c.read(blacklistOfProvider('cust-2'))!;
      expect(saved.reason, BlacklistReason.unpleasant);
      expect(saved.staffName, 'רואי חיילי', reason: 'who marked stays');
      await letToastsGo(tester);
    });
  });

  group('wherever the customer shows', () {
    testWidgets('the avatar is inked from the list of marks, or from what the row already knows', (tester) async {
      await pumpAt(
        tester,
        '/probe',
        probe: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomerAvatar(key: Key('marked'), customerId: 'cust-2', initials: 'יכ'),
            CustomerAvatar(key: Key('plain'), customerId: 'cust-1', initials: 'דל'),
            CustomerAvatar(key: Key('flagged'), customerId: 'somebody-else', initials: 'אא', blacklisted: true),
          ],
        ),
      );
      expect(avatarIn(tester, find.byKey(const Key('marked'))).blackened, isTrue);
      expect(avatarIn(tester, find.byKey(const Key('plain'))).blackened, isFalse);
      expect(avatarIn(tester, find.byKey(const Key('flagged'))).blackened, isTrue);
      expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'לקוח מושחר'), findsNWidgets(2));
    });

    testWidgets('a notice says what happened, and "פרטים" opens the whole mark', (tester) async {
      await pumpAt(
        tester,
        '/probe',
        probe: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlacklistNotice(customerId: 'cust-8', customerName: 'אורן פז', flagged: true),
            BlacklistNotice(key: Key('plain'), customerId: 'cust-1', customerName: 'דנה לוי'),
          ],
        ),
      );
      expect(find.byType(AppBanner), findsOneWidget, reason: 'nothing for a customer who is not on the list');
      expect(find.text('לקוח מושחר'), findsOneWidget);
      expect(find.text('קללות או פגיעה'), findsOneWidget);

      await tester.tap(find.text('פרטים'));
      await settle(tester);
      expect(find.textContaining('על ידי הבוט'), findsOneWidget);
      expect(find.textContaining('אם הבוט טעה, אפשר להסיר את הסימון'), findsOneWidget);
      expect(button('כרטיס הלקוח'), findsOneWidget);
      expect(button('הסרה מהרשימה'), findsOneWidget);
    });

    testWidgets('a row that only knows the customer is marked still warns, and the sheet fetches the rest', (tester) async {
      // Nobody signed in for the list of marks: the notice has only the inbox row's flag.
      final client = ApiClient(
        config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
        session: const NoSession(),
        adapter: MockApiAdapter(latency: Duration.zero),
      );
      final c = ProviderContainer(overrides: [apiClientProvider.overrideWithValue(client)]);
      await pumpAt(tester, '/probe', container: c, probe: const BlacklistNotice(customerId: 'cust-2', customerName: 'יוסי כהן', flagged: true));
      expect(find.text('לקוח מושחר'), findsOneWidget);
      expect(find.text('הסיבה בפרטי הסימון'), findsOneWidget);
      await tester.tap(find.text('פרטים'));
      await settle(tester);
      expect(find.text('הברזה מתור'), findsOneWidget);
      expect(find.textContaining('על ידי רואי חיילי'), findsOneWidget);
    });

    test('the inbox row and the decision card of a marked customer carry the mark from the server', () async {
      final client = ApiClient(
        config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
        session: const NoSession(),
        adapter: MockApiAdapter(latency: Duration.zero),
      );
      final chats = ChatsRepository(client.api);
      final byId = {for (final chat in await chats.list()) chat.id: chat};
      expect(byId['c2']!.customerBlacklisted, isTrue);
      expect(byId['c1']!.customerBlacklisted, isFalse);

      final cards = {for (final card in await BotCardsRepository(client).list()) card.customerId: card};
      expect(cards['cust-2']!.customerBlacklist!.reason, BlacklistReason.noShow);
      expect(cards['cust-1']!.customerBlacklist, isNull);

      await CustomersRepository(client.api).blacklist('cust-1', reason: BlacklistReason.abusive);
      expect((await chats.list()).firstWhere((chat) => chat.id == 'c1').customerBlacklisted, isTrue);
    });
  });

  group('after a no-show', () {
    /// A page with one button that opens the status sheet of [appointment].
    Future<ProviderContainer> pumpStatusSheet(WidgetTester tester, bool Function(Appointment a) pick) async {
      final c = signedIn();
      await warmUp(tester);
      final data = await tester.runAsync(() => c.read(calendarDataProvider.future));
      final appointment = data!.appointments.firstWhere(pick);
      await pumpAt(
        tester,
        '/probe',
        container: c,
        probe: Builder(
          builder: (context) => AppButton(label: 'סטטוס', onPressed: () => showCalSheet<void>(context, ChangeStatusSheet(id: appointment.id))),
        ),
      );
      await tester.tap(button('סטטוס'));
      await settle(tester);
      await tester.tap(find.text('לא הגיע').last);
      await tester.pump();
      await tester.tap(button('שמירה'));
      await settle(tester);
      return c;
    }

    bool open(Appointment a) => a.status == ApptStatus.confirmed || a.status == ApptStatus.pending;

    testWidgets('the app offers to mark the customer, with "הברזה מתור" chosen ahead', (tester) async {
      final c = await pumpStatusSheet(tester, (a) => open(a) && a.customerId == 'cust-1');
      expect(find.text('לסמן את דנה לוי כלקוח מושחר?'), findsOneWidget);
      expect(c.read(blacklistOfProvider('cust-1')), isNull, reason: 'a no-show marks nobody by itself');

      await tester.tap(button('סימון כמושחר'));
      await settle(tester);
      final form = tester.widget<BlacklistFormSheet>(find.byType(BlacklistFormSheet));
      expect(form.suggested, BlacklistReason.noShow);
      await tester.tap(button('סימון כמושחר'));
      await settle(tester);
      expect(c.read(blacklistOfProvider('cust-1'))!.reason, BlacklistReason.noShow);
      await letToastsGo(tester);
    });

    testWidgets('"לא עכשיו" leaves the customer as they were', (tester) async {
      final c = await pumpStatusSheet(tester, (a) => open(a) && a.customerId == 'cust-1');
      await tester.tap(find.text('לא עכשיו'));
      await settle(tester);
      expect(find.byType(BlacklistFormSheet), findsNothing);
      expect(c.read(blacklistOfProvider('cust-1')), isNull);
      await letToastsGo(tester);
    });

    testWidgets('a customer already on the list is not offered again', (tester) async {
      await pumpStatusSheet(tester, (a) => open(a) && a.customerId == 'cust-2');
      expect(find.textContaining('כלקוח מושחר?'), findsNothing);
      await letToastsGo(tester);
    });
  });
}
