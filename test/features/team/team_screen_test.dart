import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:companion/features/team/state/team_state.dart';
import 'package:companion/features/team/widgets/member_row.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'team_support.dart';

Finder row(String name) => find.ancestor(of: find.text(name), matching: find.byType(MemberRow));

Future<void> openMember(WidgetTester tester, String name) async {
  await tester.tap(find.text(name).first);
  await settleTeam(tester);
}

void main() {
  group('the list', () {
    testWidgets('shows every member by name with the count', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      for (final n in ['רואי חיילי (אני)', 'יובל אברהם', 'מיכל לוי', 'נועם דור', 'ליאור כהן']) {
        expect(find.text(n), findsOneWidget, reason: n);
      }
      expect(find.text('בעלים'), findsOneWidget);
      expect(find.text('מנהל'), findsOneWidget);
      expect(find.text('הזמנה ממתינה'), findsOneWidget);
      expect(find.text('מושבת'), findsOneWidget);
    });

    testWidgets('is right to left: title at the start (right), actions at the end (left), avatar before the text', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      expect(Directionality.of(tester.element(find.byType(AppTopBar))), TextDirection.rtl);
      final firstTab = tester.getCenter(find.descendant(of: find.byType(AppTopBar), matching: find.text('הכל')));
      final invite = tester.getCenter(find.bySemanticsLabel('הזמנת איש צוות'));
      expect(firstTab.dx, greaterThan(invite.dx), reason: 'the tabs sit on the right, the invite button on the left');

      final r = row('יובל אברהם');
      final avatar = tester.getCenter(find.descendant(of: r, matching: find.byType(AppAvatar)));
      final name = tester.getCenter(find.descendant(of: r, matching: find.text('יובל אברהם')));
      final badge = tester.getCenter(find.descendant(of: r, matching: find.byType(StatusBadge)));
      final chevron = tester.getCenter(find.descendant(of: r, matching: find.byIcon(AppIcons.forward)));
      expect(avatar.dx, greaterThan(name.dx));
      expect(name.dx, greaterThan(badge.dx));
      expect(badge.dx, greaterThan(chevron.dx), reason: 'the forward chevron closes the row on the left');
      expect(find.byIcon(AppIcons.back), findsOneWidget, reason: 'a page under More has a back arrow');
      expect(AppIcons.forward.matchTextDirection, isTrue, reason: 'the glyph flips itself, so in Hebrew it points left');
    });

    testWidgets('the filter control narrows the list', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      await tapTopTab(tester, 'מושבתים');
      await settleTeam(tester);
      expect(find.text('נועם דור'), findsOneWidget);
      expect(find.text('מיכל לוי'), findsNothing);
      await tapTopTab(tester, 'הוזמנו');
      await settleTeam(tester);
      expect(find.text('ליאור כהן'), findsOneWidget);
      expect(find.text('נועם דור'), findsNothing);
      await tapTopTab(tester, 'פעילים');
      await settleTeam(tester);
      expect(find.byType(MemberRow), findsNWidgets(3));
    });

    testWidgets('search matches name, e-mail and phone, and says when nothing matches', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      await openTopBarSearch(tester);
      await tester.enterText(find.descendant(of: find.byType(AppSearchField), matching: find.byType(EditableText)), 'מיכל');
      await settleTeam(tester);
      expect(find.byType(MemberRow), findsOneWidget);
      await tester.enterText(find.descendant(of: find.byType(AppSearchField), matching: find.byType(EditableText)), 'noam@');
      await settleTeam(tester);
      expect(find.text('נועם דור'), findsOneWidget);
      await tester.enterText(find.descendant(of: find.byType(AppSearchField), matching: find.byType(EditableText)), 'קקקק');
      await settleTeam(tester);
      expect(find.text('לא נמצאו תוצאות'), findsOneWidget);
      expect(find.byType(MemberRow), findsNothing);
    });

    testWidgets('an empty filter offers to show everyone', (tester) async {
      await pumpTeam(tester, FakeTeamRepository(members: [member('owner', 'רואי חיילי', role: StaffRole.owner)]));
      await tapTopTab(tester, 'מושבתים');
      await settleTeam(tester);
      expect(find.text('אין אנשי צוות במסנן הזה'), findsOneWidget);
      await tester.tap(button('הצגת הכל'));
      await settleTeam(tester);
      expect(find.byType(MemberRow), findsOneWidget);
    });

    testWidgets('a member who is not an admin cannot invite', (tester) async {
      await pumpTeam(tester, FakeTeamRepository(), viewerId: 'michal', admin: false);
      expect(find.bySemanticsLabel('הזמנת איש צוות'), findsNothing);
      expect(find.text('מיכל לוי (אני)'), findsOneWidget);
    });
  });

  group('loading, failing, offline', () {
    testWidgets('shows skeleton rows while the team loads', (tester) async {
      final gate = Completer<void>();
      await pumpTeam(tester, FakeTeamRepository(gate: gate), settle: false);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ListRowSkeleton), findsWidgets);
      expect(find.byType(MemberRow), findsNothing);
      gate.complete();
      await settleTeam(tester);
      expect(find.byType(MemberRow), findsNWidgets(5));
    });

    testWidgets('a failed first load says so and retry loads again', (tester) async {
      final repo = FakeTeamRepository(listError: AppError.network);
      await pumpTeam(tester, repo);
      expect(find.text('לא הצלחנו לטעון את הצוות'), findsOneWidget);
      expect(find.text('אין חיבור לשרת. בדקו את החיבור ונסו שוב.'), findsOneWidget);
      repo.listError = null;
      await tester.tap(button('ניסיון חוזר'));
      await settleTeam(tester);
      expect(find.byType(MemberRow), findsNWidgets(5));
    });

    testWidgets('a failed refresh keeps the list and shows the offline strip', (tester) async {
      final repo = FakeTeamRepository();
      final container = await pumpTeam(tester, repo);
      repo.listError = AppError.network;
      await container.read(teamListProvider.notifier).refresh();
      await settleTeam(tester);
      expect(find.text('אין חיבור. מציגים את הצוות השמור.'), findsOneWidget);
      expect(find.byType(MemberRow), findsNWidgets(5));
    });

    testWidgets('an empty studio says so', (tester) async {
      await pumpTeam(tester, FakeTeamRepository(members: []));
      expect(find.text('אין עדיין אנשי צוות'), findsOneWidget);
      expect(button('הזמנת איש צוות'), findsOneWidget);
    });
  });

  group('the member sheet', () {
    testWidgets('shows contact details, hours and calendar for an admin, with the management section', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      await openMember(tester, 'מיכל לוי');
      expect(find.text('פרטי איש צוות'), findsOneWidget);
      expect(find.text('michal@inkmindtattoos.com'), findsWidgets);
      expect(find.text('052-1112233'), findsOneWidget);
      expect(find.text('יומן גוגל'), findsOneWidget);
      expect(find.text('מחובר'), findsOneWidget);
      expect(find.text('ניהול'), findsOneWidget);
      expect(button('מחיקת איש צוות'), findsOneWidget);
      expect(button('עריכת פרטים'), findsOneWidget);
      // Latin values read left to right inside the Hebrew sheet.
      final email = find.descendant(of: find.byType(KeyValueRow), matching: find.text('michal@inkmindtattoos.com'));
      expect(Directionality.of(tester.element(email)), TextDirection.ltr);
    });

    testWidgets('lists working days in week order', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      await openMember(tester, 'רואי חיילי (אני)');
      expect(find.text('יום ראשון'), findsOneWidget);
      expect(find.text('יום שני'), findsOneWidget);
      expect(find.text('10:00–19:00'), findsNWidgets(2));
      expect(find.text('אמן קעקועים ובעלי הסטודיו'), findsOneWidget);
      expect(find.text('החשבון שלי'), findsOneWidget);
      expect(find.text('ניהול'), findsNothing, reason: 'nobody manages their own role from here');
    });

    testWidgets('a member without admin rights sees details but no management and cannot edit others', (tester) async {
      await pumpTeam(tester, FakeTeamRepository(), viewerId: 'michal', admin: false);
      await openMember(tester, 'יובל אברהם');
      expect(find.text('ניהול'), findsNothing);
      expect(button('עריכת פרטים'), findsNothing);
      expect(button('סגירה'), findsOneWidget);
    });

    testWidgets('a pending invite shows its expiry and a resend that returns a new link', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'ליאור כהן');
      expect(find.textContaining('ההזמנה נשלחה ועדיין לא אושרה'), findsOneWidget);
      expect(find.textContaining('עוד 5 ימים'), findsOneWidget);
      await tester.tap(button('שליחת הזמנה מחדש'));
      await settleTeam(tester);
      expect(repo.calls, contains('resend lior'));
      expect(find.text('הזמנה חדשה נשלחה'), findsOneWidget);
      expect(find.text('לא הצלחנו לשלוח אימייל. שלחו להם את הקישור בעצמכם.'), findsOneWidget);
      expect(find.text('הקישור מוצג פעם אחת בלבד. שמרו אותו לפני שתסגרו.'), findsOneWidget);
    });

    testWidgets('changing the role asks the server and shows the new role', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'מיכל לוי');
      await tester.ensureVisible(find.widgetWithText(AppSelectField, 'תפקיד'));
      await tester.tap(find.widgetWithText(AppSelectField, 'תפקיד'));
      await settleTeam(tester);
      await tester.tap(find.text('מנהל').last);
      await settleTeam(tester);
      expect(repo.calls.last, contains('update michal'));
      expect(repo.calls.last, contains('role=admin'));
      expect(find.text('התפקיד עודכן למנהל'), findsOneWidget);
    });

    testWidgets('switching a member off confirms first, then marks them inactive', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'מיכל לוי');
      await tester.ensureVisible(find.byType(AppSwitch));
      await tester.tap(find.byType(AppSwitch));
      await settleTeam(tester);
      expect(find.text('השבתת מיכל לוי'), findsOneWidget);
      await tester.tap(button('ביטול').last);
      await settleTeam(tester);
      expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);

      await tester.tap(find.byType(AppSwitch));
      await settleTeam(tester);
      await tester.tap(button('השבתה'));
      await settleTeam(tester);
      expect(repo.calls.last, contains('active=false'));
      expect(repo.members.firstWhere((m) => m.id == 'michal').active, isFalse);
      expect(find.text('מיכל לוי הושבת'), findsOneWidget);
    });

    testWidgets('the last owner cannot be switched off: the server refusal is shown and nothing changes', (tester) async {
      final repo = FakeTeamRepository(members: [
        member('owner', 'רואי חיילי', role: StaffRole.owner),
        member('admin', 'יובל אברהם', role: StaffRole.admin),
      ]);
      await pumpTeam(tester, repo, viewerId: 'admin');
      await openMember(tester, 'רואי חיילי');
      await tester.ensureVisible(find.byType(AppSwitch));
      await tester.tap(find.byType(AppSwitch));
      await settleTeam(tester);
      await tester.tap(button('השבתה'));
      await settleTeam(tester);
      expect(find.text('חייב להישאר לפחות בעלים פעיל אחד בסטודיו.'), findsOneWidget);
      expect(repo.members.firstWhere((m) => m.id == 'owner').active, isTrue);
    });

    testWidgets('deleting asks for confirmation and removes the member', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'נועם דור');
      await tester.ensureVisible(button('מחיקת איש צוות'));
      await tester.tap(button('מחיקת איש צוות'));
      await settleTeam(tester);
      expect(find.text('מחיקת נועם דור'), findsOneWidget);
      await tester.tap(button('מחיקה'));
      await settleTeam(tester);
      expect(repo.calls, contains('remove noam'));
      expect(find.text('נועם דור'), findsNothing);
      expect(find.byType(MemberRow), findsNWidgets(4));
    });

    testWidgets('hours: the member edits their own week and saves it whole', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'רואי חיילי (אני)');
      await tester.tap(find.text('עריכה'));
      await settleTeam(tester);
      expect(find.text('שעות עבודה'), findsWidgets);
      await tester.tap(find.byType(AppSwitch).at(1)); // Monday off
      await tester.pump();
      await tester.tap(button('שמירה'));
      await settleTeam(tester);
      expect(repo.calls.last, startsWith('update owner '));
      expect(repo.calls.last, endsWith('hours=0:10:00-19:00'));
      expect(find.text('שעות העבודה נשמרו'), findsOneWidget);
    });

    testWidgets('hours: an admin may edit another member, a plain member may not', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      await openMember(tester, 'מיכל לוי');
      expect(find.text('עריכה'), findsOneWidget);
    });

    testWidgets('hours: a member without admin rights has no edit link on someone else', (tester) async {
      await pumpTeam(tester, FakeTeamRepository(), viewerId: 'michal', admin: false);
      await openMember(tester, 'יובל אברהם');
      expect(find.text('עריכה'), findsNothing);
    });

    testWidgets('hours: turning every day off is refused before the server is asked', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'רואי חיילי (אני)');
      await tester.tap(find.text('עריכה'));
      await settleTeam(tester);
      for (final i in [0, 1]) {
        await tester.tap(find.byType(AppSwitch).at(i));
        await tester.pump();
      }
      await tester.tap(button('שמירה'));
      await settleTeam(tester);
      expect(find.text('חובה להגדיר לפחות יום עבודה אחד פעיל'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);
    });

    testWidgets('editing saves only what changed', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'מיכל לוי');
      await tester.tap(button('עריכת פרטים'));
      await settleTeam(tester);
      expect(find.text('עריכת פרטים'), findsWidgets);
      await type(tester, 'טלפון', '054-9998877');
      await tester.tap(button('שמירה'));
      await settleTeam(tester);
      expect(repo.calls.last, 'update michal name=null phone=054-9998877 portfolio=null bio=null role=null active=null');
      expect(find.text('הפרטים נשמרו'), findsOneWidget);
    });

    testWidgets('editing validates the name before it asks the server', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await openMember(tester, 'מיכל לוי');
      await tester.tap(button('עריכת פרטים'));
      await settleTeam(tester);
      await type(tester, 'שם מלא', ' ');
      await tester.tap(button('שמירה'));
      await settleTeam(tester);
      expect(find.text('שם מלא הוא שדה חובה'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('update')), isEmpty);
    });
  });

  group('inviting', () {
    testWidgets('validates, sends, shows the link once and lets you copy it', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

      await tester.tap(find.bySemanticsLabel('הזמנת איש צוות'));
      await settleTeam(tester);
      expect(find.text('הזמנת איש צוות'), findsWidgets);
      await tester.tap(button('שליחת הזמנה'));
      await settleTeam(tester);
      expect(find.text('שם מלא הוא שדה חובה'), findsOneWidget);
      expect(find.text('נא להזין אימייל תקין'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('invite')), isEmpty);

      await type(tester, 'שם מלא', 'דנה פרידמן');
      await type(tester, 'אימייל', 'dana@inkmindtattoos.com');
      await tester.tap(button('שליחת הזמנה'));
      await settleTeam(tester);
      expect(repo.calls.last, 'invite דנה פרידמן dana@inkmindtattoos.com staff');
      expect(find.text('ההזמנה נשלחה'), findsOneWidget);
      expect(find.text('האימייל נשלח אל dana@inkmindtattoos.com'), findsOneWidget);
      await tester.tap(button('העתקת קישור'));
      await settleTeam(tester);
      expect(copied, startsWith('https://app.inkmind.test/invite?token='));

      await tester.tap(button('סיום'));
      await settleTeam(tester);
      expect(find.byType(MemberRow), findsNWidgets(6));
      expect(find.text('דנה פרידמן'), findsOneWidget);
    });

    testWidgets('a taken e-mail is reported above the form', (tester) async {
      await pumpTeam(tester, FakeTeamRepository());
      await tester.tap(find.bySemanticsLabel('הזמנת איש צוות'));
      await settleTeam(tester);
      await type(tester, 'שם מלא', 'כפילות');
      await type(tester, 'אימייל', 'michal@inkmindtattoos.com');
      await tester.tap(button('שליחת הזמנה'));
      await settleTeam(tester);
      expect(find.text('כתובת אימייל זו כבר קיימת במערכת.'), findsOneWidget);
      expect(find.text('ההזמנה נשלחה'), findsNothing);
    });

    testWidgets('the role is chosen from an options sheet', (tester) async {
      final repo = FakeTeamRepository();
      await pumpTeam(tester, repo);
      await tester.tap(find.bySemanticsLabel('הזמנת איש צוות'));
      await settleTeam(tester);
      await tester.tap(find.widgetWithText(AppSelectField, 'תפקיד'));
      await settleTeam(tester);
      await tester.tap(find.text('מנהל').last);
      await settleTeam(tester);
      await type(tester, 'שם מלא', 'שירה');
      await type(tester, 'אימייל', 'shira@inkmindtattoos.com');
      await tester.tap(button('שליחת הזמנה'));
      await settleTeam(tester);
      expect(repo.calls.last, 'invite שירה shira@inkmindtattoos.com admin');
    });
  });
}
