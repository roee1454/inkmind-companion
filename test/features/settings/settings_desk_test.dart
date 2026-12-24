import 'dart:async';

import 'package:companion/core/auth/passkeys/passkey_repository.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/core/platform/microphone_permission.dart';
import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/features/onboarding/data/setup_repository.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/settings/widgets/biometric_permission_card.dart' show biometricName;
import 'package:companion/features/settings/widgets/settings_frame.dart';
import 'package:companion/features/team/data/team_models.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

import '../../support/passkey_fakes.dart';
import '../notifications/notification_permission_fake.dart';
import '../team/team_support.dart';
import 'settings_support.dart';

/// The settings on a computer: the list and the open page are two cards side by side, and a setting is one line with its
/// control at the end.
const _wide = Size(1440, 900);

/// The windows a page must hold in without an overflow (a test fails by itself when something overflows).
const _windows = [Size(1024, 700), Size(1100, 768), _wide, Size(1920, 1080)];

Finder _row(String title) => find.ancestor(of: find.text(title), matching: find.byType(AppListRow)).first;
Finder _line(String title) => find.ancestor(of: find.text(title), matching: find.byType(SettingsLine)).first;
Finder _button(String label) => find.widgetWithText(AppButton, label);
AppButton _buttonOf(WidgetTester tester, String label) => tester.widget<AppButton>(_button(label));

final _halfWay = studioSetupOf({SetupStepId.whatsapp: true, SetupStepId.workHours: true});

void main() {
  group('the list', () {
    testWidgets('stands beside the open page, marks its row and has the account at its foot', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.calendar, size: _wide);
      expect(tester.widget<AppListRow>(_row('סנכרון התורים ליומן שלך')).selected, isTrue);
      expect(tester.widget<AppListRow>(_row('הקו שהלקוחות כותבים אליו')).selected, isFalse);
      expect(_button('התנתקות'), findsOneWidget);
      await tester.tap(_row('מתי פנייה אבודה ומתי לקוח רדום'));
      await settleSettings(tester);
      expect(find.text('ייעוץ שנעלם'), findsOneWidget);
    });

    testWidgets('/settings opens the first page', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), size: _wide);
      expect(h.location, SettingsPaths.whatsapp);
    });

    testWidgets('/settings opens the setup while the bot cannot book yet, and the setup is one row of the list', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), size: _wide, setup: _halfWay);
      expect(h.location, SettingsPaths.setup);
      expect(find.text('שלב 1: נשארו 2 צעדים'), findsOneWidget);
      expect(find.byType(AppSwitch), findsNothing, reason: '"only what is missing" is the setup page itself');
      expect(find.text('חיבורים'), findsOneWidget, reason: 'the list stays whole');
    });

    testWidgets('a part that did not load is said once, with one retry for all of them', (tester) async {
      final repo = FakeSettingsRepository(errors: {'whatsapp': AppError.network, 'calendar': AppError.network});
      await pumpSettings(tester, repo, at: SettingsPaths.tracking, size: _wide);
      expect(find.text('לא הצלחנו לטעון חלק מההגדרות'), findsOneWidget);
      repo.errors = {};
      await tester.tap(_button('ניסיון חוזר'));
      await settleSettings(tester);
      expect(find.text('לא הצלחנו לטעון חלק מההגדרות'), findsNothing);
    });
  });

  testWidgets('the development resets stand at the end of the list', (tester) async {
    await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.tracking, size: const Size(1440, 1400), devTools: FakeDevTools(isEnabled: true));
    expect(find.text('כלי פיתוח'), findsOneWidget);
    expect(find.textContaining('איפוס '), findsWidgets);
  });

  group('the setup page', () {
    testWidgets('shows the steps of the stage in hand, and another stage on a press', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.setup, size: _wide, setup: _halfWay);
      expect(find.text('תשלום ומקדמה'), findsOneWidget);
      expect(find.text('תיק עבודות'), findsNothing);
      await tester.tap(find.text('שהבוט יענה טוב יותר'));
      await settleSettings(tester);
      expect(find.text('תיק עבודות'), findsOneWidget);
      await tester.tap(find.text('תשלום ומקדמה'));
      await settleSettings(tester);
      expect(h.location, SettingsPaths.botDeposit);
    });

    testWidgets('a studio that is ready has no such page', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.setup, size: _wide);
      expect(h.location, SettingsPaths.whatsapp);
    });
  });

  group('WhatsApp', () {
    testWidgets('what is missing on the server opens the details by itself, and they fold', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.whatsapp, size: _wide);
      expect(find.text('חסר פרט אחד'), findsOneWidget);
      expect(find.text('טוקן אימות'), findsOneWidget);
      await tester.tap(find.text('פרטי החיבור'));
      await settleSettings(tester);
      expect(find.text('טוקן אימות'), findsNothing);
    });

    testWidgets('a check that passes names the line', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.whatsapp, size: _wide);
      await tester.tap(_button('בדיקת חיבור'));
      await settleSettings(tester);
      expect(find.textContaining('החיבור תקין'), findsOneWidget);
      expect(find.text('+972 50-123-4567'), findsOneWidget);
    });

    testWidgets('a line that Meta turns down is "failed" on the page and in the list; no network says nothing about it', (tester) async {
      final repo = FakeSettingsRepository(
        errors: {'testWhatsapp': const AppError(code: 'whatsapp_connection_failed', message: 'בדיקת החיבור נכשלה (401)')},
      );
      await pumpSettings(tester, repo, at: SettingsPaths.whatsapp, size: _wide);
      await tester.tap(_button('בדיקת חיבור'));
      await settleSettings(tester);
      expect(find.text('החיבור נכשל'), findsNWidgets(2));
      expect(find.text('בדיקת החיבור נכשלה (401)'), findsOneWidget);

      repo.errors = {'testWhatsapp': AppError.network};
      await tester.tap(_button('בדיקת חיבור'));
      await settleSettings(tester);
      expect(find.text('החיבור נכשל'), findsNothing);
      expect(find.text(AppError.network.message), findsOneWidget);
    });

    testWidgets('a line that is not set up cannot be checked, and says how it is connected', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(whatsappConfigured: false), at: SettingsPaths.whatsapp, size: _wide);
      expect(find.text('איך מחברים'), findsOneWidget);
      expect(find.text('התבניות יופיעו אחרי שהקו יתחבר'), findsOneWidget);
    });

    testWidgets('three errors are shown and the rest on a press; a long one opens in place', (tester) async {
      final long = 'בדיקת החיבור נכשלה (400): ${'Unsupported get request. ' * 12}';
      await pumpSettings(
        tester,
        FakeSettingsRepository(
          whatsappErrors: [
            WhatsAppError(id: 'e0', source: 'test_connection', message: long, createdAt: DateTime.now()),
            for (var i = 1; i < 5; i++)
              WhatsAppError(id: 'e$i', source: 'webhook_processing', message: 'שגיאה מספר $i', createdAt: DateTime.now()),
          ],
        ),
        at: SettingsPaths.whatsapp,
        size: _wide,
      );
      expect(find.text('שגיאה מספר 2'), findsOneWidget);
      expect(find.text('שגיאה מספר 3'), findsNothing);
      await tester.tap(_button('עוד 2 שגיאות'));
      await settleSettings(tester);
      expect(find.text('שגיאה מספר 4'), findsOneWidget);
      final folded = tester.getSize(find.textContaining('Unsupported')).height;
      await tester.tap(find.textContaining('Unsupported'));
      await settleSettings(tester);
      expect(tester.getSize(find.textContaining('Unsupported')).height, greaterThan(folded));
    });

    testWidgets('diagnostics that did not load are said, with a retry that works', (tester) async {
      final repo = FakeSettingsRepository(whatsappDetailsFail: true);
      await pumpSettings(tester, repo, at: SettingsPaths.whatsapp, size: _wide);
      expect(find.text('לא הצלחנו לטעון את פרטי החיבור והשגיאות'), findsOneWidget);
      repo.whatsappDetailsFail = false;
      await tester.tap(_button('ניסיון חוזר'));
      await settleSettings(tester);
      expect(find.text('פרטי החיבור'), findsOneWidget);
    });

    testWidgets('an artist sees the state and the templates only', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.whatsapp, size: _wide, role: StaffRole.staff);
      expect(find.text('וואטסאפ עסקי'), findsOneWidget);
      expect(find.text('התבניות של הבוט'), findsOneWidget);
      expect(_button('בדיקת חיבור'), findsNothing);
      expect(find.text('פרטי החיבור'), findsNothing);
    });
  });

  testWidgets('Google Calendar: disconnecting says that the approval goes too, and a member of the team is one line', (tester) async {
    final repo = FakeSettingsRepository(
      calendars: [
        CalendarConnection(staffId: 's1', staffName: 'דנה כהן', email: 'dana@studio.test', connectedAt: DateTime(2026, 11, 3)),
        CalendarConnection(staffId: 's2', staffName: 'מיכל לוי', email: null, connectedAt: DateTime(2026, 11, 15)),
      ],
    );
    await pumpSettings(tester, repo, at: SettingsPaths.calendar, size: _wide);
    expect(find.text('יומנים של הצוות (1)'), findsOneWidget);
    expect(find.descendant(of: _line('מיכל לוי'), matching: _button('ניתוק')), findsOneWidget);
    await tester.tap(_button('ניתוק היומן'));
    await settleSettings(tester);
    expect(find.textContaining('וההרשאה בגוגל תבוטל'), findsOneWidget);
  });

  group('the studio', () {
    testWidgets('an artist reads facts, not dead fields', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.studio, size: _wide, role: StaffRole.staff);
      expect(find.byType(AppTextField), findsNothing);
      expect(find.descendant(of: _line('שם הסטודיו'), matching: find.text('INK MIND')), findsOneWidget);
      expect(find.descendant(of: _line('כתובת הסטודיו'), matching: find.text('לא הוגדר')), findsOneWidget);
    });

    testWidgets('the save bar shows only once something changed', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.studio, size: _wide);
      expect(_button('שמירה'), findsNothing);
      await tester.enterText(find.byType(AppTextField).last, 'הרצל 5');
      await settleSettings(tester);
      await tapSave(tester);
      expect(repo.calls, contains('studio INK MIND, address הרצל 5'));
    });
  });

  group('tracking', () {
    testWidgets('a number is chosen from the list under its field and saved at once', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.tracking, size: _wide);
      await tester.tap(find.text('אחרי 3 ימים'));
      await settleSettings(tester);
      await tester.tap(find.text('אחרי 5 ימים').last);
      await settleSettings(tester);
      expect(repo.calls, contains('updateProjectPolicy {consultationFollowupDays: 5}'));
      expect(find.descendant(of: _line('מעקב אחרי ייעוץ'), matching: find.text('אחרי 5 ימים')), findsOneWidget);
    });

    testWidgets('an artist reads the numbers and has nothing to press', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.tracking, size: _wide, role: StaffRole.staff);
      expect(find.text('אחרי 30 יום'), findsOneWidget);
      expect(find.byType(AppSelectField), findsNothing);
    });

    testWidgets('while it loads the names stand and the numbers wait', (tester) async {
      final gate = Completer<void>();
      await pumpSettings(tester, FakeSettingsRepository(gates: {'projectPolicy': gate}), at: SettingsPaths.tracking, size: _wide);
      expect(find.text('לקוח רדום'), findsOneWidget);
      expect(find.byType(AppSkeleton), findsWidgets);
      gate.complete();
      await settleSettings(tester);
      expect(find.text('אחרי 12 חודשים'), findsOneWidget);
    });
  });

  group('permissions', () {
    Future<void> open(
      WidgetTester tester, {
      required NotificationPermission notifications,
      MicrophonePermission microphone = MicrophonePermission.granted,
      List<Passkey> passkeys = const [],
    }) => pumpSettings(
      tester,
      FakeSettingsRepository(),
      at: SettingsPaths.permissions,
      size: _wide,
      notifications: FakePermission(notifications),
      microphone: FakeMicrophone(microphone),
      passkeys: FakePasskeys(passkeys: [...passkeys]),
    );

    testWidgets('only the first thing that is missing has the filled button', (tester) async {
      await open(tester, notifications: NotificationPermission.undecided, microphone: MicrophonePermission.undecided);
      expect(_buttonOf(tester, 'הפעלת התראות').style, AppButtonStyle.primary);
      expect(_buttonOf(tester, 'אישור המיקרופון').style, AppButtonStyle.secondary);
      expect(_buttonOf(tester, 'הפעלת ${biometricName()}').style, AppButtonStyle.secondary);
      await tester.tap(_button('הפעלת התראות'));
      await settleSettings(tester);
      expect(_button('הפעלת התראות'), findsNothing);
      expect(_buttonOf(tester, 'אישור המיקרופון').style, AppButtonStyle.primary);
    });

    testWidgets('a device that signs in this way is a line that can be removed', (tester) async {
      await open(
        tester,
        notifications: NotificationPermission.granted,
        passkeys: [Passkey(id: 'p1', deviceName: 'iPhone', backedUp: true, createdAt: DateTime(2026, 12, 1), lastUsedAt: null)],
      );
      expect(find.text('הופעל ב־1 בדצמבר 2026'), findsOneWidget);
      await tester.tap(find.descendant(of: _line('iPhone'), matching: _button('הסרה')));
      await settleSettings(tester);
      expect(find.text('iPhone'), findsNothing);
    });
  });

  testWidgets('notification choices: a member of the team opens in place, one at a time, and saves at once', (tester) async {
    final team = FakeTeamRepository(
      members: [
        member('s1', 'דנה כהן', role: StaffRole.owner),
        member('michal', 'מיכל לוי', level: NotificationLevel.mine),
        member('yuval', 'יובל אברהם', role: StaffRole.admin, notifications: false, level: NotificationLevel.system),
      ],
    );
    final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.permissions, size: const Size(1440, 1400), team: team);
    await tester.tap(find.text('ניהול התראות'));
    await settleSettings(tester);
    await tester.tap(find.text('מיכל לוי'));
    await settleSettings(tester);
    expect(find.text('הבחירה שמורה בחשבון של מיכל, ואפשר לשנות אותה גם משם.'), findsOneWidget);
    await tester.tap(find.text('כל התראות המערכת').last);
    await settleSettings(tester);
    expect(find.descendant(of: _line('מיכל לוי'), matching: find.text('כל המערכת')), findsOneWidget);
    await tester.tap(find.text('יובל אברהם'));
    await settleSettings(tester);
    expect(find.textContaining('בחשבון של מיכל'), findsNothing);
    expect(find.textContaining('בחשבון של יובל'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('חזרה'));
    await settleSettings(tester);
    expect(h.location, SettingsPaths.permissions);
  });

  group('holds in every window with long names', () {
    final long = 'אלכסנדרה־ולנטינה דה לה קרוז בן־שושן מונטגומרי, אמנית אורחת מברצלונה';
    for (final size in _windows) {
      testWidgets('${size.width.toInt()} wide', (tester) async {
        final repo = FakeSettingsRepository(
          studioInfo: StudioInfo(
            name: long,
            timezone: 'America/Argentina/Buenos_Aires',
            currency: 'GBP',
            address: '$long 132, קומה 14',
            logoUrl: null,
          ),
          projectPolicyData: const ProjectPolicy(consultationFollowupDays: 365, dormantAfterMonths: 120),
          calendars: [
            CalendarConnection(staffId: 's1', staffName: long, email: 'a.very.long.address.of.a.tattoo.studio.artist@studio.test', connectedAt: DateTime(2026, 11, 3)),
            CalendarConnection(staffId: 's2', staffName: long, email: null, connectedAt: DateTime(2026, 11, 15)),
          ],
        );
        for (final path in [
          SettingsPaths.whatsapp,
          SettingsPaths.calendar,
          SettingsPaths.studio,
          SettingsPaths.tracking,
          SettingsPaths.permissions,
          SettingsPaths.setup,
        ]) {
          for (final role in [StaffRole.owner, StaffRole.staff]) {
            await pumpSettings(
              tester,
              repo,
              at: path,
              role: role,
              size: size,
              setup: role == StaffRole.owner ? _halfWay : null,
              notifications: FakePermission(NotificationPermission.undecided),
              microphone: FakeMicrophone(MicrophonePermission.undecided),
              passkeys: FakePasskeys(),
              team: FakeTeamRepository(
                members: [member('s1', long, role: role), member('s2', long, level: NotificationLevel.everything)],
              ),
            );
            expect(tester.takeException(), isNull, reason: '$path as ${role.name}');
            if (path != SettingsPaths.permissions) continue;
            // The choices of notifications are a page under this one; an owner opens a member's too.
            await tester.tap(find.text('ניהול התראות'));
            await settleSettings(tester);
            if (role == StaffRole.owner) {
              await tester.ensureVisible(find.text(long).last);
              await tester.pump();
              await tester.tap(find.text(long).last);
              await settleSettings(tester);
              expect(find.textContaining('הבחירה שמורה בחשבון של'), findsOneWidget);
            }
            expect(tester.takeException(), isNull, reason: 'the choices as ${role.name}');
          }
        }
      });
    }
  });
}
