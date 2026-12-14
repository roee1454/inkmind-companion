import '../../support/finders.dart';

import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/settings/screens/notifications_settings_screen.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RefreshIndicator;

import '../notifications/notification_permission_fake.dart';
import 'settings_support.dart';

const subtitle = 'הרשאת התראות במכשיר הזה';
Finder row() =>
    find.ancestor(of: find.text(subtitle), matching: find.byType(AppListRow));

Future<FakePermission> open(
  WidgetTester tester,
  NotificationPermission status, {
  NotificationPermission answer = NotificationPermission.granted,
}) async {
  final permission = FakePermission(status, answer: answer);
  await pumpSettings(
    tester,
    FakeSettingsRepository(),
    at: SettingsPaths.notifications,
    notifications: permission,
  );
  return permission;
}

void main() {
  testWidgets(
    'the settings list has a notifications row with the state, and it opens the page',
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
      expect(find.byType(NotificationsSettingsScreen), findsOneWidget);
      expect(topLocation(h.router).path, SettingsPaths.notifications);
    },
  );

  testWidgets('off: says so and turns notifications on from its button', (
    tester,
  ) async {
    final permission = await open(tester, NotificationPermission.undecided);
    expect(find.text('ההתראות כבויות'), findsOneWidget);
    await tester.tap(find.text('הפעלת התראות'));
    await settleSettings(tester);
    expect(permission.requests, 1);
    expect(find.text('ההתראות מופעלות במכשיר הזה'), findsOneWidget);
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
      expect(find.text('ההתראות חסומות'), findsOneWidget);
      await tester.tap(find.text('פתיחת הגדרות המכשיר'));
      await settleSettings(tester);
      expect(permission.settingsOpened, 1);
    },
  );

  testWidgets('on: nothing to press', (tester) async {
    await open(tester, NotificationPermission.granted);
    expect(find.text('ההתראות מופעלות במכשיר הזה'), findsOneWidget);
    expect(find.text('פעילות'), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets(
    'an iPhone outside the home screen is told to install the app first',
    (tester) async {
      await open(tester, NotificationPermission.installFirst);
      expect(find.textContaining('צריך להתקין את האפליקציה'), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    },
  );

  testWidgets('a device that cannot show notifications says so', (
    tester,
  ) async {
    await open(tester, NotificationPermission.unsupported);
    expect(find.text('המכשיר הזה לא תומך בהתראות'), findsOneWidget);
  });
}
