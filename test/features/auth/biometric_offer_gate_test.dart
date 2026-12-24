import 'package:companion/core/auth/passkeys/passkey_service.dart';
import 'package:companion/core/platform/pwa_install.dart';
import 'package:companion/features/auth/state/biometric_offer.dart';
import 'package:companion/features/auth/widgets/biometric_offer_gate.dart';
import 'package:companion/features/settings/widgets/biometric_permission_card.dart' show biometricName;
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/passkey_fakes.dart';
import '../notifications/notification_permission_test.dart' show FakeInstall;

const _delay = Duration(milliseconds: 20);

Future<void> _pump(WidgetTester tester, FakePasskeys passkeys, BiometricOfferStore store) async {
  final container = ProviderContainer(
    overrides: [
      passkeyPlatformProvider.overrideWithValue(passkeys),
      passkeyRepositoryProvider.overrideWithValue(passkeys),
      pwaInstallProvider.overrideWithValue(FakeInstall(InstallOffer.none)),
      biometricOfferStoreProvider.overrideWithValue(store),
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
          child: BiometricOfferGate(delay: _delay, child: const Scaffold(body: Text('app'))),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(_delay * 2);
  await tester.pumpAndSettle();
}

void main() {
  final title = 'כניסה מהירה עם ${biometricName()}?';

  testWidgets('offers the sheet once, and enabling creates a passkey and is remembered', (tester) async {
    final passkeys = FakePasskeys();
    final store = BiometricOfferStore(null);
    await _pump(tester, passkeys, store);
    expect(find.text(title), findsOneWidget);

    await tester.tap(find.text('הפעלת ${biometricName()}'));
    await tester.pumpAndSettle();
    expect(passkeys.created, 1);
    expect(find.text(title), findsNothing);
    expect(store.seen, isTrue);
  });

  testWidgets('"not now" is final on this device', (tester) async {
    final passkeys = FakePasskeys();
    final store = BiometricOfferStore(null);
    await _pump(tester, passkeys, store);
    await tester.tap(find.text('לא עכשיו'));
    await tester.pumpAndSettle();
    expect(passkeys.created, 0);
    expect(store.seen, isTrue);

    await _pump(tester, passkeys, store);
    expect(find.text(title), findsNothing);
  });

  testWidgets('a device that cannot do it is not asked', (tester) async {
    await _pump(tester, FakePasskeys(supported: false), BiometricOfferStore(null));
    expect(find.text(title), findsNothing);
  });

  testWidgets('a device that was offered before is not asked again', (tester) async {
    final store = BiometricOfferStore(null)..markSeen();
    await _pump(tester, FakePasskeys(), store);
    expect(find.text(title), findsNothing);
  });

  testWidgets('on a computer a failure is said in the dialog, which stays open', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: DeskScope(desk: Desk.page, child: child!)),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(onPressed: () => showBiometricOffer(context, register: () async => throw AppError.network), child: const Text('open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הפעלת ${biometricName()}'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBanner), matching: find.textContaining('אין חיבור לשרת')), findsOneWidget);
    expect(find.text(title), findsOneWidget);
  });
}
