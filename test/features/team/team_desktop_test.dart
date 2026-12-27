import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:companion/features/team/screens/member_pane.dart';
import 'package:companion/features/team/widgets/member_row.dart';
import 'package:companion/features/team/widgets/member_week.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'team_support.dart';

void main() {
  const desktop = Size(1440, 900);

  Finder inPane(Finder f) => find.descendant(of: find.byType(MemberPane), matching: f);

  Future<void> open(WidgetTester tester, String name) async {
    await tester.tap(find.descendant(of: find.byType(MemberRow), matching: find.text(name)));
    await settleTeam(tester);
  }

  Future<void> press(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await settleTeam(tester);
  }

  testWidgets('on a computer the first member opens beside the list, with no dialog', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    expect(find.byType(MasterDetail), findsOneWidget);
    expect(find.byType(MemberPane), findsOneWidget);
    expect(inPane(find.text('החשבון שלי')), findsOneWidget);
    expect(inPane(find.textContaining('owner@inkmindtattoos.com')), findsOneWidget);
    expect(inPane(find.textContaining('052-1112233')), findsOneWidget);
    expect(inPane(find.text('יומן גוגל מחובר')), findsOneWidget);
    expect(inPane(find.text('חבר מאז ינואר 2026')), findsOneWidget);
    expect(find.text('פרטי איש צוות'), findsNothing, reason: 'the phone sheet is not used');
  });

  testWidgets('clicking a member swaps the pane, and the admin sees the management of someone else', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    expect(find.text('ניהול'), findsNothing, reason: 'nobody manages themselves');
    await open(tester, 'יובל אברהם');
    expect(inPane(find.textContaining('admin@inkmindtattoos.com')), findsOneWidget);
    expect(find.text('ניהול'), findsOneWidget);
    expect(find.text('מחיקת איש צוות'), findsOneWidget);
    expect(find.text('עריכת פרטים'), findsOneWidget);
    expect(find.text('היומן של יובל'), findsOneWidget);
    expect(find.text('חסימת זמן'), findsOneWidget);
  });

  testWidgets('an artist sees a colleague without editing, projects or management, and all of their own page', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop, viewerId: 'michal', admin: false);
    for (final t in ['עריכת פרטים', 'עריכה', 'חסימת זמן', 'פרויקטים פתוחים']) {
      expect(inPane(find.text(t)), findsWidgets, reason: t);
    }
    expect(find.text('ניהול'), findsNothing);
    await open(tester, 'יובל אברהם');
    expect(find.text('היומן של יובל'), findsOneWidget);
    for (final t in ['עריכת פרטים', 'עריכה', 'חסימת זמן', 'פרויקטים פתוחים', 'לקוחות פעילים', 'ניהול']) {
      expect(inPane(find.text(t)), findsNothing, reason: t);
    }
    expect(find.bySemanticsLabel('הזמנת איש צוות'), findsNothing);
  });

  testWidgets('a member filtered out of the list hands the pane to the first one left, and an empty filter to nobody', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    await tapTopTabFinder(tester, 'מושבתים');
    await settleTeam(tester);
    expect(inPane(find.textContaining('noam@inkmindtattoos.com')), findsOneWidget);
    await tester.enterText(find.descendant(of: find.byType(AppSearchField), matching: find.byType(EditableText)), 'קקקק');
    await settleTeam(tester);
    expect(find.text('לא נמצאו תוצאות'), findsOneWidget);
    expect(find.text('בחרו איש צוות'), findsOneWidget);
  });

  testWidgets('a team that did not load is one card with a way to try again', (tester) async {
    final repo = FakeTeamRepository(listError: AppError.network);
    await pumpTeam(tester, repo, size: desktop);
    expect(find.byType(MasterDetail), findsNothing);
    repo.listError = null;
    await tester.tap(button('ניסיון חוזר'));
    await settleTeam(tester);
    expect(find.byType(MemberPane), findsOneWidget);
  });

  testWidgets('while the team loads one spinner stands in the list and the page beside it is quiet', (tester) async {
    final gate = Completer<void>();
    await pumpTeam(tester, FakeTeamRepository(gate: gate), size: desktop, settle: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(AppLoading), findsOneWidget);
    expect(find.text('בחרו איש צוות'), findsNothing);
    gate.complete();
    await settleTeam(tester);
    expect(find.byType(MemberPane), findsOneWidget);
  });

  testWidgets('projects that did not load say so, and no figure turns into a zero', (tester) async {
    // Nothing answers for projects and appointments here.
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    expect(find.text('לא הצלחנו לטעון את הפרויקטים.'), findsOneWidget);
    expect(find.text('לא הצלחנו לטעון את התורים.'), findsOneWidget);
    expect(find.text('אין פרויקטים פתוחים.'), findsNothing);
    expect(find.descendant(of: find.byType(AppStatRow), matching: find.text('—')), findsNWidgets(4));
  });

  testWidgets('the week shows every day, with both shifts of a day that has two', (tester) async {
    final team = [member('owner', 'רואי חיילי', role: StaffRole.owner, hours: [window(2, 16, 20), window(2, 10, 14)])];
    for (final (size, words) in [(desktop, ['10:00\nעד 14:00', '16:00\nעד 20:00']), (const Size(1920, 900), ['10:00 עד 14:00', '16:00 עד 20:00'])]) {
      await pumpTeam(tester, FakeTeamRepository(members: team), size: size);
      final week = find.byType(MemberWeek);
      for (final w in words) {
        expect(find.descendant(of: week, matching: find.text(w)), findsOneWidget, reason: '$w at ${size.width}');
      }
      expect(find.descendant(of: week, matching: find.text('סגור')), findsNWidgets(6));
    }
  });

  testWidgets('hours: one field a day, and a day that was not touched keeps its second shift', (tester) async {
    final repo = FakeTeamRepository(members: [member('owner', 'רואי חיילי', role: StaffRole.owner, hours: [window(0, 10, 14), window(0, 16, 20), window(1, 10, 19)])]);
    await pumpTeam(tester, repo, size: desktop);
    await press(tester, find.text('עריכה'));
    expect(find.byType(AppTimeRangeField), findsNWidgets(2));
    await tester.tap(find.byType(AppSwitch).at(1)); // Monday off
    await tester.pump();
    await tester.tap(button('שמירה'));
    await settleTeam(tester);
    expect(repo.calls.last, endsWith('hours=0:10:00-14:00,0:16:00-20:00'));
  });

  testWidgets('the role opens a menu under its field, each with what it may do', (tester) async {
    final repo = FakeTeamRepository();
    await pumpTeam(tester, repo, size: desktop);
    await open(tester, 'מיכל לוי');
    await press(tester, inPane(find.byType(AppSelectField)));
    expect(find.text('שליטה מלאה בסטודיו. חייב להישאר לפחות בעלים פעיל אחד.'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(AppMenuItem), matching: find.text('מנהל')));
    await settleTeam(tester);
    expect(repo.calls.last, contains('update michal'));
    expect(repo.calls.last, contains('role=admin'));
    expect(find.text('התפקיד עודכן למנהל'), findsOneWidget);
  });

  testWidgets('an invite is written and sent from the keyboard, with a role from the menu', (tester) async {
    final repo = FakeTeamRepository();
    await pumpTeam(tester, repo, size: desktop);
    await tester.tap(find.bySemanticsLabel('הזמנת איש צוות'));
    await settleTeam(tester);
    await tester.tap(find.byType(AppSelectField).last);
    await settleTeam(tester);
    expect(find.descendant(of: find.byType(AppMenuItem), matching: find.text('בעלים')), findsNothing, reason: 'nobody is invited as an owner');
    await tester.tap(find.descendant(of: find.byType(AppMenuItem), matching: find.text('מנהל')));
    await settleTeam(tester);
    await type(tester, 'שם מלא', 'שירה');
    await type(tester, 'אימייל', 'shira@inkmindtattoos.com');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleTeam(tester);
    expect(repo.calls.last, 'invite שירה shira@inkmindtattoos.com admin');
    expect(find.descendant(of: find.byType(AppTextField), matching: find.text('העתקת קישור')), findsOneWidget);
  });

  testWidgets('a pending invite is sent again from the page', (tester) async {
    final repo = FakeTeamRepository();
    await pumpTeam(tester, repo, size: desktop);
    await open(tester, 'ליאור כהן');
    expect(find.textContaining('עוד 5 ימים'), findsOneWidget);
    await tester.tap(button('שליחת הזמנה מחדש'));
    await settleTeam(tester);
    expect(repo.calls, contains('resend lior'));
    expect(find.text('הזמנה חדשה נשלחה'), findsOneWidget);
  });

  for (final width in [1024.0, 1100.0, 1440.0, 1920.0]) {
    testWidgets('long names and a busy week hold at $width', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 0.55; // The test font is about twice as wide as a real letter.
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final long = member(
        'jean-baptiste.alexandre.lacroix-benshushan-of-a-very-long-studio',
        'Jean-Baptiste Alexandre Lacroix בן־שושן הלוי',
        role: StaffRole.admin,
        invited: true,
        hours: [for (var d = 0; d < 6; d++) ...[window(d, 9, 13), window(d, 14, 22)]],
      );
      await pumpTeam(tester, FakeTeamRepository(members: [member('owner', 'רואי חיילי', role: StaffRole.owner), long]), size: Size(width, 700));
      await open(tester, long.name);
      expect(find.text('ניהול'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> tapTopTabFinder(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text(label)));
  await tester.pump();
}
