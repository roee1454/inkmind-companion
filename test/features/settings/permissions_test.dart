import '../../support/finders.dart';

import 'package:companion/core/platform/microphone_permission.dart';
import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/core/auth/passkeys/passkey_platform.dart';
import 'package:companion/features/settings/screens/permissions_screen.dart';
import 'package:companion/features/settings/widgets/biometric_permission_card.dart'
    show biometricName;
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RefreshIndicator;

import 'package:companion/core/auth/passkeys/passkey_repository.dart';

import '../../support/passkey_fakes.dart';
import '../notifications/notification_permission_fake.dart';
import 'settings_support.dart';

const subtitle = 'התראות, מיקרופון ואימות ביומטרי במכשיר הזה';
Finder row() =>
    find.ancestor(of: find.text(subtitle), matching: find.byType(AppListRow));

Future<FakePermission> open(
  WidgetTester tester,
  NotificationPermission status, {
  NotificationPermission answer = NotificationPermission.granted,
  FakePasskeys? passkeys,
  FakeMicrophone? microphone,
}) async {
  final permission = FakePermission(status, answer: answer);
  await pumpSettings(
    tester,
    FakeSettingsRepository(),
    at: SettingsPaths.permissions,
    notifications: permission,
    passkeys: passkeys,
    microphone: microphone,
  );
  return permission;
}

void main() {
  testWidgets(
    'the settings list has a permissions row with the state, and it opens the page',
    (tester) async {
      final permission = FakePermission(NotificationPermission.undecided);
      final h = await pumpSettings(
        tester,
        FakeSettingsRepository(),
        notifications: permission,
      );
      await tester.scrollUntilVisible(
        find.text(subtitle),
        300,
        scrollable: find
            .descendant(
              of: find.byType(RefreshIndicator),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('כבויות'), findsOneWidget);
      await tester.ensureVisible(row());
      await tester.pump();
      await tester.tap(row());
      await settleSettings(tester);
      expect(find.byType(PermissionsScreen), findsOneWidget);
      expect(topLocation(h.router).path, SettingsPaths.permissions);
    },
  );

  testWidgets('off: says so and turns notifications on from its button', (
    tester,
  ) async {
    final permission = await open(tester, NotificationPermission.undecided);
    expect(find.text('כבויות'), findsOneWidget);
    await tester.tap(find.text('הפעלת התראות'));
    await settleSettings(tester);
    expect(permission.requests, 1);
    expect(find.text('פעילות'), findsOneWidget);
    expect(find.text('הפעלת התראות'), findsNothing);
  });

  testWidgets(
    'refused in the system dialog: the page then points to the device settings',
    (tester) async {
      final permission = await open(
        tester,
        NotificationPermission.undecided,
        answer: NotificationPermission.blocked,
      );
      await tester.tap(find.text('הפעלת התראות'));
      await settleSettings(tester);
      expect(find.text('חסומות'), findsOneWidget);
      await tester.tap(find.text('פתיחת הגדרות המכשיר'));
      await settleSettings(tester);
      expect(permission.settingsOpened, 1);
    },
  );

  testWidgets('on: nothing to press', (tester) async {
    await open(tester, NotificationPermission.granted);
    expect(find.text('פעילות'), findsOneWidget);
    expect(find.text('פעילות'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'הפעלת התראות'), findsNothing);
  });

  testWidgets(
    'an iPhone outside the home screen is told to install the app first',
    (tester) async {
      await open(tester, NotificationPermission.installFirst);
      expect(find.textContaining('צריך להתקין את האפליקציה'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'הפעלת התראות'), findsNothing);
    },
  );

  testWidgets('a device that cannot show notifications says so', (
    tester,
  ) async {
    await open(tester, NotificationPermission.unsupported);
    expect(find.textContaining('לא מאפשרים להציג התראות'), findsOneWidget);
  });

  group('microphone', () {
    testWidgets('not decided: asks from the button and then shows it on', (
      tester,
    ) async {
      final mic = FakeMicrophone(MicrophonePermission.undecided);
      await open(tester, NotificationPermission.granted, microphone: mic);
      expect(find.text('מיקרופון ואודיו'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'אישור המיקרופון'));
      await settleSettings(tester);
      expect(mic.requests, 1);
      expect(find.widgetWithText(AppButton, 'אישור המיקרופון'), findsNothing);
    });

    testWidgets('refused: points to the device settings', (tester) async {
      final mic = FakeMicrophone(MicrophonePermission.blocked);
      await open(tester, NotificationPermission.granted, microphone: mic);
      expect(find.text('חסום'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'פתיחת הגדרות המכשיר'));
      await settleSettings(tester);
      expect(mic.settingsOpened, 1);
    });
  });

  group('biometric sign-in', () {
    testWidgets('a device without support says so and offers nothing', (
      tester,
    ) async {
      await open(tester, NotificationPermission.granted);
      expect(find.text('לא נתמך'), findsOneWidget);
      expect(find.textContaining('הפעלת '), findsNothing);
    });

    testWidgets('off: turns it on from the button and lists the device', (
      tester,
    ) async {
      final passkeys = FakePasskeys();
      await open(tester, NotificationPermission.granted, passkeys: passkeys);
      expect(find.text('כבוי'), findsOneWidget);
      await tester.tap(
        find.widgetWithText(AppButton, 'הפעלת ${biometricName()}'),
      );
      await settleSettings(tester);
      expect(passkeys.created, 1);
      expect(find.text('פעיל'), findsOneWidget);
      expect(
        find.text('אנדרואיד'),
        findsOneWidget,
      ); // the test host runs as Android
      expect(find.byTooltip('הסרת המכשיר'), findsOneWidget);
    });

    testWidgets(
      'closing the system dialog changes nothing and shows no error',
      (tester) async {
        final passkeys = FakePasskeys()..failWith = passkeyCancelled;
        await open(tester, NotificationPermission.granted, passkeys: passkeys);
        await tester.tap(
          find.widgetWithText(AppButton, 'הפעלת ${biometricName()}'),
        );
        await settleSettings(tester);
        expect(passkeys.created, 0);
        expect(find.text('כבוי'), findsOneWidget);
        expect(find.text(passkeyCancelled.message), findsNothing);
      },
    );

    testWidgets('a registered device can be removed', (tester) async {
      final passkeys = FakePasskeys(
        passkeys: [
          Passkey(
            id: 'p1',
            deviceName: 'iPhone',
            backedUp: true,
            createdAt: DateTime(2026, 12, 1),
            lastUsedAt: null,
          ),
        ],
      );
      await open(tester, NotificationPermission.granted, passkeys: passkeys);
      expect(find.text('iPhone'), findsOneWidget);
      await tester.tap(find.byTooltip('הסרת המכשיר'));
      await settleSettings(tester);
      expect(passkeys.passkeys, isEmpty);
      expect(find.text('כבוי'), findsOneWidget);
    });
  });
}
