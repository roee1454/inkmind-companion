import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/bot_cards/data/bot_card_models.dart' show EstimateTerms;
import 'package:companion/features/projects/data/project_models.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/features/projects/logic/booking_logic.dart';
import 'package:companion/features/projects/modals/project_estimate_sheet.dart';
import 'package:companion/features/projects/screens/project_screen.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'projects_support.dart';

/// From a project whose consultation is over: the estimate goes to the customer, and the bot finds the time.
class _Recording extends FlakyProjectsRepository {
  _Recording(super.inner);
  final sent = <(String, EstimateTerms)>[];
  AppError? failure;

  @override
  Future<void> sendEstimate(String id, EstimateTerms t) async {
    sent.add((id, t));
    if (failure case final AppError e) throw e;
    await super.sendEstimate(id, t);
  }
}

ProjectFinance finance({int credit = 0, List<FinanceAppt> appointments = const [], List<FinancePayment> payments = const []}) =>
    ProjectFinance(billed: 0, paid: credit, refunded: 0, due: 0, credit: credit, appointments: appointments, payments: payments, depositApplication: 'first_session');

void main() {
  const send = 'שליחת הערכה';
  const book = 'קביעת סשן ראשון';
  Finder sheet(Finder f) => find.descendant(of: find.byType(ProjectEstimateSheet), matching: f);

  Future<({ProviderContainer container, _Recording repo})> open(WidgetTester tester, String id, {Size size = const Size(1280, 2600), List<Override> overrides = const []}) async {
    final client = mockApiClient();
    final repo = _Recording(ProjectsRepository(client.api));
    final container = await pumpProjects(
      tester,
      repo,
      size: size,
      page: size.width < 700 ? ProjectScreen(projectId: id) : null,
      overrides: [apiClientProvider.overrideWithValue(client), ...overrides],
    );
    container.read(selectedProjectProvider.notifier).set(id);
    await settleProjects(tester);
    return (container: container, repo: repo);
  }

  Future<void> press(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await settleProjects(tester);
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(sheet(find.byType(EditableText)).at(0), '800');
    await tester.enterText(sheet(find.byType(EditableText)).at(1), '1200');
    // A computer picks the length from a list, a phone sees them all.
    if (sheet(find.text('בחרו משך')).evaluate().isNotEmpty) await press(tester, sheet(find.text('בחרו משך')));
    await press(tester, find.text('3 שעות').last);
  }

  testWidgets('a computer: the filled button opens it, and once sent the project waits for the customer', (tester) async {
    final p = await open(tester, 'p-13', overrides: [projectFinanceProvider('p-13').overrideWith((ref) async => finance(credit: 100))]);
    expect(find.text('הצעד הבא: לשלוח ללקוח הערכה'), findsOneWidget);
    expect(find.widgetWithText(AppButton, book), findsOneWidget, reason: 'booking by hand stays');
    await press(tester, find.widgetWithText(AppButton, send));

    expect(sheet(find.text('הלקוח כבר שילם ₪100, וזה יורד מהמקדמה.')), findsOneWidget);
    await fill(tester);
    expect(tester.widget<AppButton>(sheet(find.widgetWithText(AppButton, 'שליחת ההערכה'))).onPressed, isNull, reason: 'the deposit is a choice nobody made yet');
    await press(tester, sheet(find.text('₪200')));
    expect(sheet(find.textContaining('הבוט יבקש עוד ₪100.')), findsOneWidget);
    await press(tester, sheet(find.widgetWithText(AppButton, 'שליחת ההערכה')));

    expect(p.repo.sent, [('p-13', (priceMin: 800, priceMax: 1200, durationMinutes: 180, sessions: 1, deposit: 200))]);
    expect(find.byType(ProjectEstimateSheet), findsNothing);
    expect(find.text('ההערכה נשלחה, והבוט ימשיך עם הלקוח למועד'), findsOneWidget);
    expect((await p.container.read(projectDetailProvider('p-13').future)).stage, 'quoted');
    expect(find.widgetWithText(AppButton, send), findsNothing);
    expect(find.widgetWithText(AppButton, book), findsOneWidget);
  });

  testWidgets('a phone: both buttons stand at the bottom, and a refusal is said in the sheet', (tester) async {
    final p = await open(tester, 'p-13', size: const Size(390, 1200));
    expect(find.widgetWithText(AppButton, book), findsOneWidget);
    await press(tester, find.widgetWithText(AppButton, send));
    await fill(tester);
    await press(tester, sheet(find.text('בלי מקדמה')));
    p.repo.failure = const AppError(code: 'whatsapp_window_closed', message: 'עברו 24 שעות', status: 409);
    await press(tester, sheet(find.widgetWithText(AppButton, 'שליחת ההערכה')));
    expect(sheet(find.text('עברו 24 שעות')), findsOneWidget);
    expect(sheet(find.text('800')), findsOneWidget, reason: 'what was filled stays');
  });

  testWidgets('an estimate that was sent can be sent again from the menu, starting from its price', (tester) async {
    await open(tester, 'p-15');
    expect(find.widgetWithText(AppButton, send), findsNothing);
    await press(tester, find.bySemanticsLabel('פעולות').first);
    await press(tester, find.text('שליחת הערכה חדשה'));
    final prices = tester.widgetList<EditableText>(sheet(find.byType(EditableText))).map((t) => t.controller.text.replaceAll(',', ''));
    expect(prices, ['1200', '1500']);
  });

  testWidgets('a project with a session has nothing to send', (tester) async {
    await open(tester, 'p-17');
    await press(tester, find.bySemanticsLabel('פעולות').first);
    expect(find.textContaining('שליחת הערכה'), findsNothing);
  });

  test('a deposit of an appointment that did not happen is not promised', () {
    FinanceAppt appt(String status) => FinanceAppt(id: 'a', kind: 'consultation', status: status, start: DateTime(2026), chargeWaived: false);
    const deposit = FinancePayment(id: 'p', appointmentId: 'a', kind: 'deposit', method: 'bit', amount: 100, status: 'verified');
    expect(paidBeforeFirst(finance(credit: 100, appointments: [appt('completed')], payments: [deposit])), 100);
    expect(paidBeforeFirst(finance(credit: 100, appointments: [appt('no_show')], payments: [deposit])), 0);
    expect(paidBeforeFirst(finance()), 0);
  });
}
