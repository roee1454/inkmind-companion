import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'projects_support.dart';

const wide = Size(1280, 2600);

/// The projects and the calendar must share one offline server to see each other's changes. [server] is one a test has
/// already changed.
Future<({ProviderContainer container, ApiClient client})> openProject(WidgetTester tester, String id, {ApiClient? server}) async {
  final client = server ?? mockApiClient();
  final container = await pumpProjects(
    tester,
    ProjectsRepository(client.api),
    size: wide,
    overrides: [apiClientProvider.overrideWithValue(client)],
  );
  container.read(selectedProjectProvider.notifier).set(id);
  await settleProjects(tester);
  return (container: container, client: client);
}

void main() {
  group('the next step on a project panel', () {
    testWidgets('after the consultation and the quote it offers to book the first session', (tester) async {
      await openProject(tester, 'p-15');
      expect(find.text('ממתינים לתשובת הלקוח להצעה ₪1,200–1,500'), findsOneWidget, reason: 'the quote range');
      expect(find.textContaining('הצעד הבא: לקבוע את הסשן הראשון.'), findsOneWidget, reason: 'one banner says both');
      expect(find.text('0 מתוך ~2 סשנים'), findsOneWidget, reason: 'the estimate, over the appointments');
      expect(find.widgetWithText(AppButton, 'קביעת סשן ראשון'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'עריכה'), findsOneWidget);
      expect(find.text('סימון כהושלם'), findsNothing, reason: 'it stays in the menu');
    });

    testWidgets('a project in progress with nothing booked says how long it has been', (tester) async {
      await openProject(tester, 'p-17');
      expect(find.text('אין סשן הבא · עברו 3 שבועות'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'קביעת סשן 3'), findsOneWidget);
    });

    testWidgets('a project with a session waiting to be closed, or one coming, has no such card', (tester) async {
      await openProject(tester, 'p-1');
      expect(find.textContaining('הצעד הבא'), findsNothing);
      expect(find.textContaining('אין סשן הבא'), findsNothing);
      expect(find.widgetWithText(AppButton, 'סגירת סשן 3'), findsOneWidget);
    });
  });

  group('booking a session from the panel', () {
    testWidgets('the sheet suggests three free times, the nearest first, and booking one moves the project to booked', (tester) async {
      final r = await openProject(tester, 'p-15');
      await tester.tap(find.widgetWithText(AppButton, 'קביעת סשן ראשון'));
      await settleProjects(tester);
      expect(find.text('קביעת סשן ראשון'), findsWidgets);
      expect(find.textContaining(' · מתוך ~2 סשנים'), findsOneWidget, reason: 'the project, the customer and the artist stand before it');
      expect(find.text('ליאור נחום'), findsWidgets, reason: 'the customer is already known');
      expect(find.text('הכי קרוב'), findsOneWidget);
      // Three suggested times and, on a computer, "another time" as a fourth radio (no chips there).
      expect(find.byType(AppRadio), findsNWidgets(4));
      expect(find.text('מועד אחר'), findsOneWidget);
      expect(find.textContaining('משך: 4 שעות'), findsOneWidget, reason: 'no earlier session to copy, so the default');

      await tester.tap(find.widgetWithText(AppButton, 'קביעת סשן ראשון').last);
      await settleProjects(tester);
      expect(find.textContaining('סשן 1 נקבע ל-'), findsOneWidget);
      // The panel loaded the project again: a session is booked, so there is nothing left to suggest.
      expect(find.textContaining('הצעד הבא'), findsNothing);
      final detail = await r.container.read(projectDetailProvider('p-15').future);
      expect(detail.stage, 'booked');
      expect(detail.timeline.where((a) => a.kind == 'session' && a.status == 'confirmed'), hasLength(1));
    });

    testWidgets('"another time" asks for a day and an hour', (tester) async {
      await openProject(tester, 'p-17');
      await tester.tap(find.widgetWithText(AppButton, 'קביעת סשן 3'));
      await settleProjects(tester);
      expect(find.textContaining('משך: 2:30 שעות, כמו הסשן הקודם'), findsOneWidget);
      await tester.tap(find.text('מועד אחר'));
      await settleProjects(tester);
      expect(find.text('תאריך'), findsNWidgets(2), reason: 'the field, beside the column of the payments table under the sheet');
      expect(find.text('שעה אחרת'), findsOneWidget);
    });
  });

  group('closing a session', () {
    Future<void> openClose(WidgetTester tester) async {
      await tester.tap(find.widgetWithText(AppButton, 'סגירת סשן 2'));
      await settleProjects(tester);
      await tester.tap(find.descendant(of: find.byType(AmountPresets), matching: find.text('₪1,500')));
      await settleProjects(tester);
    }

    testWidgets('the sheet asks whether it was the last session, off by default', (tester) async {
      await openProject(tester, 'p-18');
      await tester.tap(find.widgetWithText(AppButton, 'סגירת סשן 2'));
      await settleProjects(tester);
      expect(find.text('הסשן האחרון?'), findsOneWidget);
      final s = tester.widget<AppSwitch>(find.byWidgetPredicate((w) => w is AppSwitch && w.semanticLabel == 'הסשן האחרון?'));
      expect(s.value, isFalse);
    });

    testWidgets('closing it offers the next session, and booking it from there works', (tester) async {
      await openProject(tester, 'p-18');
      await openClose(tester);
      await tester.tap(find.widgetWithText(AppButton, 'סגירת הסשן'));
      await settleProjects(tester);
      expect(find.text('סשן 2 נסגר · ₪1,500'), findsOneWidget);
      expect(find.text('2 מתוך ~2 סשנים הושלמו'), findsOneWidget);
      expect(find.text('לקבוע את סשן 3 עכשיו?'), findsOneWidget);
      // On a computer the interval is a segmented control, not chips.
      for (final t in ['שבועיים', '3 שבועות', 'חודש']) {
        expect(find.descendant(of: find.byType(AppSegmentedControl), matching: find.text(t)), findsOneWidget);
      }
      expect(find.byType(AppRadio), findsNWidgets(4));
      expect(find.text('אחר כך'), findsOneWidget);
      expect(find.text('זה היה הסשן האחרון'), findsOneWidget);

      await tester.tap(find.descendant(of: find.byType(AppSegmentedControl), matching: find.text('חודש')));
      await settleProjects(tester);
      expect(find.byType(AppRadio), findsNWidgets(4), reason: 'suggestions are computed again');

      await tester.tap(find.widgetWithText(AppButton, 'קביעת סשן 3').last);
      await settleProjects(tester);
      expect(find.textContaining('סשן 3 נקבע ל-'), findsOneWidget);
    });

    testWidgets('"this was the last session" completes the project', (tester) async {
      await openProject(tester, 'p-18');
      await openClose(tester);
      await tester.tap(find.widgetWithText(AppButton, 'סגירת הסשן'));
      await settleProjects(tester);
      await tester.tap(find.text('זה היה הסשן האחרון'));
      await settleProjects(tester);
      expect(find.text('הפרויקט סומן כהושלם'), findsOneWidget);
      expect(find.text('הפרויקט הושלם.'), findsOneWidget);
    });

    testWidgets('with the switch on it offers to complete the project instead of scheduling', (tester) async {
      await openProject(tester, 'p-18');
      await openClose(tester);
      await tester.tap(find.byWidgetPredicate((w) => w is AppSwitch && w.semanticLabel == 'הסשן האחרון?'));
      await settleProjects(tester);
      await tester.tap(find.widgetWithText(AppButton, 'סגירת הסשן'));
      await settleProjects(tester);
      expect(find.text('לסמן את הפרויקט כהושלם?'), findsOneWidget);
      expect(find.text('לקבוע את סשן 3 עכשיו?'), findsNothing);
      await tester.tap(find.widgetWithText(AppButton, 'סימון הפרויקט כהושלם'));
      await settleProjects(tester);
      expect(find.text('הפרויקט הושלם.'), findsOneWidget);
    });

    testWidgets('when the next session is already booked there is nothing to ask', (tester) async {
      await openProject(tester, 'p-1');
      await tester.tap(find.widgetWithText(AppButton, 'סגירת סשן 3'));
      await settleProjects(tester);
      await tester.tap(find.descendant(of: find.byType(AmountPresets), matching: find.text('₪2,100')));
      await settleProjects(tester);
      await tester.tap(find.widgetWithText(AppButton, 'סגירת הסשן'));
      await settleProjects(tester);
      expect(find.text('עכשיו?'), findsNothing);
      expect(find.text('הסשן נסגר'), findsOneWidget, reason: 'just the toast');
    });
  });
}
