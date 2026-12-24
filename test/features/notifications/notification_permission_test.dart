import 'dart:async';

import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/core/platform/pwa_install.dart';
import 'package:companion/features/notifications/permission/notification_permission_banner.dart';
import 'package:companion/features/notifications/permission/notification_permission_gate.dart';
import 'package:companion/features/notifications/permission/notification_permission_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'notification_permission_fake.dart';
import '../../support/finders.dart';

class FakeInstall implements PwaInstall {
  FakeInstall(this.offer);
  @override
  InstallOffer offer;
  @override
  InstallPlatform get platform => InstallPlatform.android;
  @override
  InstallBrowser get browser => InstallBrowser.chromium;
  @override
  bool get canPromptNative => offer == InstallOffer.native;
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<bool> install() async => false;
  @override
  void snooze(Duration duration) {}
}

const _delay = Duration(milliseconds: 20);

Future<ProviderContainer> pump(
  WidgetTester tester,
  FakePermission permission, {
  InstallOffer install = InstallOffer.none,
  NotificationOfferStore? store,
  Widget child = const Scaffold(body: Text('app')),
}) async {
  final container = ProviderContainer(
    overrides: [
      notificationPermissionServiceProvider.overrideWithValue(permission),
      pwaInstallProvider.overrideWithValue(FakeInstall(install)),
      notificationOfferStoreProvider.overrideWithValue(store ?? NotificationOfferStore(null)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: NotificationPermissionGate(delay: _delay, child: child),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(_delay * 2);
  await tester.pumpAndSettle();
  return container;
}

void main() {
  group('the offer', () {
    testWidgets('opens a friendly sheet first, and the system dialog only from its button', (tester) async {
      final permission = FakePermission(NotificationPermission.undecided);
      await pump(tester, permission);
      expect(find.text('להפעיל התראות?'), findsOneWidget);
      expect(permission.requests, 0);

      await tester.tap(find.text('הפעלת התראות'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(find.text('להפעיל התראות?'), findsNothing);
      expect(find.text('ההתראות הופעלו'), findsOneWidget);
    });

    testWidgets('"not now" closes it, is remembered and never opens the system dialog', (tester) async {
      final permission = FakePermission(NotificationPermission.undecided);
      final store = NotificationOfferStore(null);
      await pump(tester, permission, store: store);
      await tester.tap(find.text('לא עכשיו'));
      await tester.pumpAndSettle();
      expect(permission.requests, 0);
      expect(store.canOffer(DateTime.now()), isFalse);
      expect(store.canOffer(DateTime.now().add(notificationSnooze).add(const Duration(minutes: 1))), isTrue);
    });

    testWidgets('a refusal in the system dialog is not asked about again for a month', (tester) async {
      final permission = FakePermission(NotificationPermission.undecided, answer: NotificationPermission.blocked);
      final store = NotificationOfferStore(null);
      await pump(tester, permission, store: store);
      await tester.tap(find.text('הפעלת התראות'));
      await tester.pumpAndSettle();
      expect(find.text('ההתראות הופעלו'), findsNothing);
      expect(store.canOffer(DateTime.now().add(const Duration(days: 29))), isFalse);
      expect(store.canOffer(DateTime.now().add(const Duration(days: 31))), isTrue);
    });

    for (final status in [NotificationPermission.granted, NotificationPermission.blocked, NotificationPermission.unsupported, NotificationPermission.installFirst]) {
      testWidgets('nothing is offered when the state is $status', (tester) async {
        final permission = FakePermission(status);
        await pump(tester, permission);
        expect(find.text('להפעיל התראות?'), findsNothing);
        expect(permission.requests, 0);
      });
    }

    testWidgets('the home screen install offer goes first: no second sheet on top of it', (tester) async {
      await pump(tester, FakePermission(NotificationPermission.undecided), install: InstallOffer.native);
      expect(find.text('להפעיל התראות?'), findsNothing);
    });

    testWidgets('it stops after the user put it off three times', (tester) async {
      final store = NotificationOfferStore(null);
      final now = DateTime.now();
      for (var i = 0; i < notificationMaxDeferrals; i++) {
        store.deferred(now);
      }
      await pump(tester, FakePermission(NotificationPermission.undecided), store: store);
      expect(find.text('להפעיל התראות?'), findsNothing);
      expect(store.canOffer(now.add(const Duration(days: 90))), isFalse);
    });

    testWidgets('it does not open over a sheet that is already on screen', (tester) async {
      final container = ProviderContainer(
        overrides: [
          notificationPermissionServiceProvider.overrideWithValue(FakePermission(NotificationPermission.undecided)),
          pwaInstallProvider.overrideWithValue(FakeInstall(InstallOffer.none)),
          notificationOfferStoreProvider.overrideWithValue(NotificationOfferStore(null)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: NotificationPermissionGate(
                delay: const Duration(seconds: 1),
                child: Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => showModalBottomSheet<void>(context: context, builder: (_) => const Text('other sheet')),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('open'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('other sheet'), findsOneWidget);
      // The delay runs out while the other sheet is open.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('להפעיל התראות?'), findsNothing);
    });
  });

  group('the banner on the notifications page', () {
    Future<FakePermission> pumpBanner(WidgetTester tester, NotificationPermission status, {bool desk = false}) async {
      final permission = FakePermission(status);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationPermissionServiceProvider.overrideWithValue(permission),
            notificationOfferStoreProvider.overrideWithValue(NotificationOfferStore(null)),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: DeskScope(
                desk: desk ? Desk.page : Desk.none,
                child: const Scaffold(body: Align(alignment: Alignment.topCenter, child: NotificationPermissionBanner())),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return permission;
    }

    testWidgets('turns notifications on from its button, then disappears', (tester) async {
      final permission = await pumpBanner(tester, NotificationPermission.undecided);
      expect(find.text('ההתראות כבויות במכשיר הזה.'), findsOneWidget);
      await tester.tap(find.text('הפעלת התראות'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(find.textContaining('הפעילו התראות'), findsNothing);
    });

    testWidgets('when blocked it opens the device settings', (tester) async {
      final permission = await pumpBanner(tester, NotificationPermission.blocked);
      await tester.tap(find.text('פתיחת ההגדרות'));
      await tester.pumpAndSettle();
      expect(permission.settingsOpened, 1);
      expect(permission.requests, 0);
    });

    testWidgets('on an iPhone outside the home screen it explains how to install first', (tester) async {
      await pumpBanner(tester, NotificationPermission.installFirst);
      expect(find.textContaining('הוסיפו את האפליקציה למסך הבית'), findsOneWidget);
    });

    for (final status in [NotificationPermission.granted, NotificationPermission.unsupported]) {
      testWidgets('is hidden when the state is $status', (tester) async {
        await pumpBanner(tester, status);
        expect(find.byGlyph(AppIcons.bell), findsNothing);
      });
    }

    testWidgets('on a computer it turns notifications on and leaves', (tester) async {
      final permission = await pumpBanner(tester, NotificationPermission.undecided, desk: true);
      await tester.tap(find.widgetWithText(AppButton, 'הפעלת התראות'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('on a computer it closes', (tester) async {
      await pumpBanner(tester, NotificationPermission.blocked, desk: true);
      expect(find.text('פתיחת ההגדרות'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('הסתרה'));
      await tester.pumpAndSettle();
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('on an iPad, which is as wide as a computer, it does not say iPhone', (tester) async {
      await pumpBanner(tester, NotificationPermission.installFirst, desk: true);
      expect(find.textContaining('הוסיפו את האפליקציה למסך הבית'), findsOneWidget);
      expect(find.textContaining('אייפון'), findsNothing);
    });

    testWidgets('can be closed and stays closed for a while', (tester) async {
      final store = NotificationOfferStore(null);
      final permission = FakePermission(NotificationPermission.undecided);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationPermissionServiceProvider.overrideWithValue(permission),
            notificationOfferStoreProvider.overrideWithValue(store),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: NotificationPermissionBanner())),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('הסתרה'));
      await tester.pumpAndSettle();
      expect(find.textContaining('הפעילו התראות'), findsNothing);
      expect(store.bannerVisible(DateTime.now()), isFalse);
      expect(store.bannerVisible(DateTime.now().add(const Duration(days: 15))), isTrue);
    });
  });

  test('the controller re-reads the state when the app comes back from the settings', () async {
    final permission = FakePermission(NotificationPermission.blocked);
    final container = ProviderContainer(overrides: [notificationPermissionServiceProvider.overrideWithValue(permission)]);
    addTearDown(container.dispose);
    expect(await container.read(notificationPermissionProvider.future), NotificationPermission.blocked);
    permission.current = NotificationPermission.granted;
    await container.read(notificationPermissionProvider.notifier).refresh();
    expect(container.read(notificationPermissionProvider).value, NotificationPermission.granted);
  });
}
