import 'package:companion/features/team/screens/member_pane.dart';
import 'package:companion/features/team/widgets/member_row.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'team_support.dart';

void main() {
  const desktop = Size(1440, 900);

  testWidgets('on a computer the first member opens beside the list, with no dialog', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    expect(find.byType(MasterDetail), findsOneWidget);
    expect(find.byType(MemberPane), findsOneWidget);
    expect(find.text('פרטי קשר'), findsOneWidget);
    expect(find.text('owner@inkmindtattoos.com'), findsNWidgets(2), reason: 'in the row and in the pane');
    expect(find.text('פרטי איש צוות'), findsNothing, reason: 'the phone sheet is not used');
  });

  testWidgets('clicking a member swaps the pane, and the admin sees the management of someone else', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    await tester.tap(find.descendant(of: find.byType(MemberRow), matching: find.text('יובל אברהם')));
    await settleTeam(tester);
    expect(find.text('admin@inkmindtattoos.com'), findsNWidgets(2));
    expect(find.text('ניהול'), findsOneWidget);
    expect(find.text('מחיקת איש צוות'), findsOneWidget);
    expect(find.text('עריכת פרטים'), findsOneWidget);
    expect(find.text('היומן של יובל'), findsWidgets, reason: 'the button and the link to their calendar');
    expect(find.text('חסימת שעות ביומן'), findsOneWidget);
  });

  testWidgets('a member filtered out of the list hands the pane to the first one left', (tester) async {
    await pumpTeam(tester, FakeTeamRepository(), size: desktop);
    await tapTopTabFinder(tester, 'מושבתים');
    await settleTeam(tester);
    expect(find.text('noam@inkmindtattoos.com'), findsNWidgets(2));
  });
}

Future<void> tapTopTabFinder(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(AppTopBar), matching: find.text(label)));
  await tester.pump();
}
