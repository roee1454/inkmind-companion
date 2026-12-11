import 'dart:async';

import 'package:companion/core/platform/pwa_install.dart';
import 'package:companion/features/pwa/pwa_install_gate.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeInstall implements PwaInstall {
  FakeInstall(this.offer);
  @override
  InstallOffer offer;
  final controller = StreamController<void>.broadcast();
  final snoozes = <Duration>[];
  var installs = 0;
  var accept = true;

  @override
  Stream<void> get changes => controller.stream;

  @override
  Future<bool> install() async {
    installs++;
    return accept;
  }

  @override
  void snooze(Duration duration) => snoozes.add(duration);
}

Future<void> pump(WidgetTester tester, FakeInstall install) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [pwaInstallProvider.overrideWithValue(install)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Directionality(textDirection: TextDirection.rtl, child: PwaInstallGate(child: Scaffold(body: Text('app')))),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('nothing is offered when there is nothing to install', (tester) async {
    await pump(tester, FakeInstall(InstallOffer.none));
    expect(find.text('להתקין את האפליקציה?'), findsNothing);
  });

  testWidgets('Android offers the browser install and runs it from the button', (tester) async {
    final install = FakeInstall(InstallOffer.native);
    await pump(tester, install);
    expect(find.text('להתקין את האפליקציה?'), findsOneWidget);
    await tester.tap(find.text('התקנה'));
    await tester.pumpAndSettle();
    expect(install.installs, 1);
    expect(install.snoozes, isEmpty);
    expect(find.text('להתקין את האפליקציה?'), findsNothing);
  });

  testWidgets('"not now" is remembered for a week', (tester) async {
    final install = FakeInstall(InstallOffer.native);
    await pump(tester, install);
    await tester.tap(find.text('לא עכשיו'));
    await tester.pumpAndSettle();
    expect(install.installs, 0);
    expect(install.snoozes, [pwaSnooze]);
  });

  testWidgets('iOS shows the three steps instead of an install button', (tester) async {
    final install = FakeInstall(InstallOffer.iosSteps);
    await pump(tester, install);
    expect(find.textContaining('כפתור השיתוף'), findsWidgets);
    expect(find.textContaining('הוספה למסך הבית'), findsOneWidget);
    expect(find.text('התקנה'), findsNothing);
    await tester.tap(find.text('הבנתי'));
    await tester.pumpAndSettle();
    expect(install.snoozes, isEmpty);
  });

  testWidgets('the offer that arrives late (the browser prompt) still opens', (tester) async {
    final install = FakeInstall(InstallOffer.none);
    await pump(tester, install);
    install.offer = InstallOffer.native;
    install.controller.add(null);
    await tester.pumpAndSettle();
    expect(find.text('להתקין את האפליקציה?'), findsOneWidget);
  });
}
