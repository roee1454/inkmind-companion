import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/home/screens/home_screen.dart';
import 'package:companion/features/home/state/home_state.dart';
import 'package:companion/features/onboarding/data/setup_repository.dart';
import 'package:companion/features/onboarding/state/setup_state.dart';
import 'package:companion/features/waitlist/data/waitlist_models.dart';
import 'package:companion/features/waitlist/data/waitlist_repository.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart' show TestApp;
import '../projects/projects_support.dart' show mockApiClient, settleProjects, warmUp;

const _long = 'Alexandria Montgomery-Featherstonehaugh-Smythe the Third מירושלים';
final _noon = DateTime(2026, 12, 23, 9);

Appointment _appointment(int i, {String name = 'ליאור נחום'}) => Appointment(
  id: 'a$i',
  customerId: 'u$i',
  staffId: 's1',
  staffName: 'רואי חיילי',
  clientName: name,
  clientPhone: null,
  start: DateTime(2026, 12, 23, 10 + i),
  minutes: 60,
  kind: ApptKind.session,
  status: ApptStatus.confirmed,
);

ChatSummary _chat(int i, {String name = 'ענבר שלו'}) => ChatSummary(
  id: 'c$i',
  customerId: 'u$i',
  customerName: name,
  customerPhone: '050-000-0000',
  status: ChatStatus.values.first,
  control: ChatControl.staff,
  lastMessagePreview: name,
  unreadCount: 108,
  lastMessageAt: _noon,
);

WaitlistEntry _waiting(String? name, {WaitlistStatus status = WaitlistStatus.watching}) =>
    WaitlistEntry(id: 'w$name', customerId: 'u1', place: 1, status: status, joinedAt: _noon, customerName: name, artistName: name);

class _Waitlist extends Fake implements WaitlistRepository {
  _Waitlist(this.entries);
  List<WaitlistEntry>? entries;

  @override
  Future<List<WaitlistEntry>> list() async => entries ?? (throw AppError.network);
}

StudioSetup _setup({required bool botReady}) => StudioSetup(
  steps: [
    SetupStepState(id: SetupStepId.googleCalendar, stage: 1, done: botReady, dismissed: false),
    const SetupStepState(id: SetupStepId.healthForm, stage: 2, done: false, dismissed: false),
  ],
  stage: botReady ? 2 : 1,
  botReady: botReady,
  cardDismissed: false,
);

void main() {
  Future<TestApp> open(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
    int appointments = 3,
    int chats = 8,
    String name = 'ענבר שלו',
    StudioSetup? setup,
    List<Override> overrides = const [],
  }) async {
    // Every glyph of the test font is a full em wide, about twice a real letter.
    tester.platformDispatcher.textScaleFactorTestValue = 0.55;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await warmUp(tester);
    final app = TestApp(
      store: MemoryTokenStore(token: 'r'),
      overrides: [
        apiClientProvider.overrideWithValue(mockApiClient()),
        calendarClockProvider.overrideWithValue(() => _noon),
        homeTodayProvider.overrideWith((ref) async => [for (var i = 0; i < appointments; i++) _appointment(i, name: name)]),
        homeWaitingChatsProvider.overrideWithValue([for (var i = 0; i < chats; i++) _chat(i, name: name)]),
        visibleSetupProvider.overrideWithValue(setup),
        ...overrides,
      ],
    );
    await app.pump(tester, size: size);
    await settleProjects(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    return app;
  }

  Finder panel(String title) => find.ancestor(of: find.text(title), matching: find.byType(AppPanel));
  Rect at(WidgetTester tester, String title) => tester.getRect(panel(title));
  Finder text(String title, String words) => find.descendant(of: panel(title), matching: find.text(words));

  testWidgets('an ordinary day is in sight at once: two cards over three, each row as high as its highest', (tester) async {
    await open(tester);
    expect(at(tester, 'מחכה לך').height, at(tester, 'היום ביומן').height);
    expect(at(tester, 'פרויקטים שמחכים לצעד הבא').top, at(tester, 'רשימת המתנה').top);
    expect(at(tester, 'כסף פתוח').bottom, at(tester, 'רשימת המתנה').bottom);
    expect(at(tester, 'רשימת המתנה').bottom, lessThanOrEqualTo(900));
    expect(find.text('ועוד 2 בשיחות'), findsOneWidget);
  });

  testWidgets('on a narrower computer the waitlist takes a row of its own', (tester) async {
    await open(tester, size: const Size(1100, 900));
    expect(at(tester, 'רשימת המתנה').top, greaterThan(at(tester, 'כסף פתוח').bottom));
    expect(at(tester, 'רשימת המתנה').width, greaterThan(at(tester, 'מחכה לך').width));
  });

  testWidgets('long names stay inside their cards at every width', (tester) async {
    for (final width in [1024.0, 1100.0, 1366.0, 1440.0, 1920.0]) {
      await open(
        tester,
        size: Size(width, 700),
        name: _long,
        setup: _setup(botReady: true),
        overrides: [waitlistRepositoryProvider.overrideWithValue(_Waitlist([_waiting(_long), _waiting(null)]))],
      );
      expect(tester.takeException(), isNull, reason: '$width');
    }
  });

  testWidgets('with nothing waiting, the bot is said to take care of the rest only once it works', (tester) async {
    await open(tester, chats: 0, appointments: 0);
    expect(text('מחכה לך', 'הבוט מטפל בכל השאר.'), findsOneWidget);
    expect(text('היום ביומן', 'אין תורים היום'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await open(tester, chats: 0, setup: _setup(botReady: false));
    expect(find.text('אין כרגע שיחות שמחכות לך'), findsOneWidget);
    expect(find.text('הבוט מטפל בכל השאר.'), findsNothing);
    expect(find.text('הבוט עוד לא קובע תורים'), findsOneWidget);
    expect(find.text('הכנת הסטודיו'), findsNothing);
  });

  testWidgets('a part that failed says so by itself and loads again on a click', (tester) async {
    final waitlist = _Waitlist(null);
    await open(tester, overrides: [waitlistRepositoryProvider.overrideWithValue(waitlist)]);
    expect(find.text('ניסיון חוזר'), findsOneWidget, reason: 'the other parts stand');
    expect(text('רשימת המתנה', 'לא הצלחנו לטעון את רשימת ההמתנה.'), findsOneWidget);

    waitlist.entries = [_waiting('נועה', status: WaitlistStatus.offered)];
    await tester.tap(find.text('ניסיון חוזר'));
    await settleProjects(tester);
    expect(find.text('ניסיון חוזר'), findsNothing);
    expect(text('רשימת המתנה', 'לקוח אחד מחכה לתור שמתפנה. כבר הוצע לו מקום.'), findsOneWidget);
  });
}
