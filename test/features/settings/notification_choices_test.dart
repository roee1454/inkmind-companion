import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/features/settings/screens/notification_choices_screen.dart';
import 'package:companion/features/settings/screens/permissions_screen.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finders.dart';
import '../notifications/notification_permission_fake.dart';
import '../team/team_support.dart';
import 'settings_support.dart';

const mineTitle = 'רק מה שנוגע אליי';
const systemTitle = 'כל התראות המערכת';
const everythingTitle = 'כל התראות המערכת + וואטסאפ';

/// The studio of these tests: the viewer (`s1`), an artist who chose only her own, an admin with notifications off,
/// and a member who left.
List<TeamMember> studio({StaffRole me = StaffRole.owner, bool on = true, NotificationLevel level = NotificationLevel.everything}) => [
  member('s1', 'דנה כהן', role: me, notifications: on, level: level),
  member('michal', 'מיכל לוי', level: NotificationLevel.mine),
  member('yuval', 'יובל אברהם', role: StaffRole.admin, notifications: false, level: NotificationLevel.system),
  member('noam', 'נועם דור', active: false),
];

Future<FakeTeamRepository> open(
  WidgetTester tester, {
  StaffRole role = StaffRole.owner,
  List<TeamMember>? members,
  NotificationPermission device = NotificationPermission.granted,
  FakePermission? permission,
  AppError? updateError,
}) async {
  final team = FakeTeamRepository(
    members: members ?? studio(me: role),
    updateError: updateError,
  );
  await pumpSettings(
    tester,
    FakeSettingsRepository(),
    at: SettingsPaths.notificationChoices,
    role: role,
    team: team,
    notifications: permission ?? FakePermission(device),
  );
  return team;
}

/// The radio mark of the level with this title.
bool chosen(WidgetTester tester, String title) => tester
    .widget<AppRadio>(
      find.descendant(
        of: find.ancestor(of: find.text(title), matching: find.byType(Pressable)).first,
        matching: find.byType(AppRadio),
      ),
    )
    .selected;

Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settleSettings(tester);
}

void main() {
  testWidgets('an artist sees the switch and the three levels, and nothing about the rest of the team', (tester) async {
    await open(tester, role: StaffRole.staff);
    expect(find.text('ניהול התראות'), findsOneWidget);
    expect(find.text('לקבל התראות'), findsOneWidget);
    expect(find.text('בכל המכשירים שלי'), findsOneWidget);
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);
    for (final title in [mineTitle, systemTitle, everythingTitle]) {
      expect(find.text(title), findsOneWidget);
    }
    expect(chosen(tester, everythingTitle), isTrue);
    expect(chosen(tester, mineTitle), isFalse);
    expect(find.text('לקוחות שיש להם תור, בקשה או פרויקט אצלי.'), findsOneWidget);
    expect(find.text('מה מגיע לצוות'), findsNothing);
    expect(find.text('מיכל לוי'), findsNothing);
  });

  testWidgets('choosing a level saves it at once and moves the mark', (tester) async {
    final team = await open(tester, role: StaffRole.staff);
    await tapAndSettle(tester, find.text(mineTitle));
    expect(team.calls.last, 'update s1 name=null phone=null portfolio=null role=null active=null level=mine');
    expect(chosen(tester, mineTitle), isTrue);
    expect(chosen(tester, everythingTitle), isFalse);
  });

  testWidgets('the switch turns notifications off for every device and says so', (tester) async {
    final team = await open(tester, role: StaffRole.staff);
    await tapAndSettle(tester, find.byType(AppSwitch));
    expect(team.calls.where((c) => c.startsWith('update')), [
      'update s1 name=null phone=null portfolio=null role=null active=null notifications=false',
    ]);
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isFalse);
    expect(find.text('כבוי. שום דבר לא קופץ, באף מכשיר.'), findsOneWidget);
    // The level stays in reach: it still decides what the notifications screen lists.
    expect(chosen(tester, everythingTitle), isTrue);

    // The whole row is the control: its words turn them back on.
    await tapAndSettle(tester, find.text('לקבל התראות'));
    expect(team.calls.last, 'update s1 name=null phone=null portfolio=null role=null active=null notifications=true');
    expect(tester.widget<AppSwitch>(find.byType(AppSwitch)).value, isTrue);
  });

  testWidgets('a save the server refuses puts the mark back and says why', (tester) async {
    final team = await open(
      tester,
      role: StaffRole.staff,
      updateError: const AppError(code: 'network', message: 'אין חיבור לשרת. נסו שוב.'),
    );
    await tapAndSettle(tester, find.text(systemTitle));
    expect(team.calls.last, contains('level=system'));
    expect(chosen(tester, systemTitle), isFalse);
    expect(chosen(tester, everythingTitle), isTrue);
    expect(find.text('אין חיבור לשרת. נסו שוב.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('an owner is told that matters nobody is on reach them too', (tester) async {
    await open(tester);
    expect(find.text('לקוחות שיש להם תור, בקשה או פרויקט אצלי, וגם פניות שעוד לא שויכו למקעקע.'), findsOneWidget);
  });

  testWidgets('an owner sees what each active member gets', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.text('מה מגיע לצוות'));
    expect(find.text('מיכל לוי'), findsOneWidget);
    expect(find.text('רק מה שנוגע אישית'), findsOneWidget);
    expect(find.text('יובל אברהם'), findsOneWidget);
    expect(find.widgetWithText(StatusBadge, 'כבויות'), findsOneWidget);
    expect(find.text('נועם דור'), findsNothing);
    expect(find.text('פנייה שעוד לא שויכה למקעקע מגיעה לבעלים ולמנהלים, ולמי שבחר לקבל את כל התראות המערכת.'), findsOneWidget);
  });

  testWidgets('an owner changes what a member gets from the sheet of that member', (tester) async {
    final team = await open(tester);
    await tapAndSettle(tester, find.text('מיכל לוי'));
    expect(find.text('ההתראות של מיכל'), findsOneWidget);
    expect(find.text('רק מה שנוגע למיכל'), findsOneWidget);
    expect(find.text('בכל המכשירים של מיכל'), findsOneWidget);

    await tapAndSettle(tester, find.text(systemTitle).last);
    expect(team.calls.last, 'update michal name=null phone=null portfolio=null role=null active=null level=system');
    expect(team.members.firstWhere((m) => m.id == 's1').notificationLevel, NotificationLevel.everything);

    await tapAndSettle(tester, find.byType(AppSwitch).last);
    expect(team.calls.last, 'update michal name=null phone=null portfolio=null role=null active=null notifications=false');
    expect(find.text('כבוי. שום דבר לא קופץ, באף מכשיר.'), findsOneWidget);
  });

  testWidgets('a device that was never asked gets a notice with a button that asks', (tester) async {
    final permission = FakePermission(NotificationPermission.undecided);
    await open(tester, permission: permission);
    expect(find.text('במכשיר הזה ההתראות עוד לא מופעלות.'), findsOneWidget);
    await tapAndSettle(tester, find.text('הפעלה'));
    expect(permission.requests, 1);
    expect(find.text('במכשיר הזה ההתראות עוד לא מופעלות.'), findsNothing);
  });

  testWidgets('a device that blocks notifications is sent to the permissions page', (tester) async {
    await open(tester, device: NotificationPermission.blocked);
    await tapAndSettle(tester, find.text('להרשאות'));
    expect(find.byType(PermissionsScreen), findsOneWidget);
    expect(find.byType(NotificationChoicesScreen), findsNothing);
  });

  testWidgets('a device that shows notifications gets no notice', (tester) async {
    await open(tester);
    expect(find.byType(AppBanner), findsNothing);
  });

  group('the link inside the notifications card of the permissions page', () {
    Future<SettingsHarness> permissions(WidgetTester tester, List<TeamMember> members) => pumpSettings(
      tester,
      FakeSettingsRepository(),
      at: SettingsPaths.permissions,
      team: FakeTeamRepository(members: members),
      notifications: FakePermission(NotificationPermission.granted),
    );

    testWidgets('says the choice in a few words and opens the page', (tester) async {
      final h = await permissions(tester, studio(level: NotificationLevel.system));
      expect(find.text('ניהול התראות'), findsOneWidget);
      expect(find.text('כל המערכת'), findsOneWidget);
      await tapAndSettle(tester, find.text('ניהול התראות'));
      expect(find.byType(NotificationChoicesScreen), findsOneWidget);
      expect(topLocation(h.router).path, SettingsPaths.notificationChoices);

      // Back lands on the permissions page, with the choice made there.
      await tapAndSettle(tester, find.text(mineTitle));
      await tapAndSettle(tester, find.bySemanticsLabel('חזרה').last);
      expect(find.byType(NotificationChoicesScreen), findsNothing);
      expect(find.text(mineTitle), findsOneWidget);
    });

    testWidgets('says when notifications are off on every device', (tester) async {
      await permissions(tester, studio(on: false));
      expect(find.text('כבוי בכל המכשירים'), findsOneWidget);
    });
  });

  testWidgets('the old notifications address still opens the permissions page', (tester) async {
    await pumpSettings(
      tester,
      FakeSettingsRepository(),
      at: SettingsPaths.notifications,
      notifications: FakePermission(NotificationPermission.granted),
    );
    expect(find.byType(PermissionsScreen), findsOneWidget);
  });
}
