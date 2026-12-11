import 'dart:async';

import 'package:companion/core/platform/pwa_install.dart';
import 'package:companion/features/pwa/pwa_install_gate.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeInstall implements PwaInstall {
  FakeInstall(this.offer, {this.platform = InstallPlatform.android, this.browser = InstallBrowser.chromium, bool? prompt}) : canPromptNative = prompt ?? offer == InstallOffer.native;
  @override
  InstallOffer offer;
  @override
  InstallPlatform platform;
  @override
  InstallBrowser browser;
  @override
  bool canPromptNative;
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
    final install = FakeInstall(InstallOffer.manual, platform: InstallPlatform.ios, browser: InstallBrowser.safari);
    await pump(tester, install);
    expect(find.textContaining('כפתור השיתוף'), findsWidgets);
    expect(find.textContaining('גללו ובחרו'), findsOneWidget);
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

  testWidgets('the default tab follows the detected platform', (tester) async {
    await pump(tester, FakeInstall(InstallOffer.manual, platform: InstallPlatform.ios, browser: InstallBrowser.safari));
    expect(find.textContaining('גללו ובחרו'), findsOneWidget);
    expect(find.textContaining('שלוש הנקודות'), findsNothing);
  });

  testWidgets('every tab shows its steps when tapped', (tester) async {
    await pump(tester, FakeInstall(InstallOffer.native));
    expect(find.textContaining('שלוש הנקודות'), findsOneWidget);
    await tester.tap(find.text('iPhone'));
    await tester.pumpAndSettle();
    expect(find.textContaining('גללו ובחרו'), findsOneWidget);
    await tester.tap(find.text('מחשב'));
    await tester.pumpAndSettle();
    expect(find.textContaining('סמל ההתקנה'), findsOneWidget);
    expect(find.textContaining('הוספה ל-Dock'), findsOneWidget);
    await tester.tap(find.text('Android'));
    await tester.pumpAndSettle();
    expect(find.textContaining('שלוש הנקודות'), findsOneWidget);
  });

  testWidgets('"install" only on the detected tab with a native prompt', (tester) async {
    await pump(tester, FakeInstall(InstallOffer.native));
    expect(find.text('התקנה'), findsOneWidget);
    expect(find.textContaining('לחצו על ״התקנה״ והדפדפן'), findsOneWidget);
    await tester.tap(find.text('iPhone'));
    await tester.pumpAndSettle();
    expect(find.text('התקנה'), findsNothing);
    expect(find.text('הבנתי'), findsOneWidget);
    await tester.tap(find.text('Android'));
    await tester.pumpAndSettle();
    expect(find.text('התקנה'), findsOneWidget);
  });

  testWidgets('without a native prompt the primary button is "got it" and closes without snoozing', (tester) async {
    final install = FakeInstall(InstallOffer.manual);
    await pump(tester, install);
    expect(find.text('התקנה'), findsNothing);
    await tester.tap(find.text('הבנתי'));
    await tester.pumpAndSettle();
    expect(install.snoozes, isEmpty);
    expect(find.text('להתקין את האפליקציה?'), findsNothing);
  });

  testWidgets('desktop Safari lists the Dock steps first', (tester) async {
    await pump(tester, FakeInstall(InstallOffer.manual, platform: InstallPlatform.desktop, browser: InstallBrowser.safari));
    final dock = tester.getTopLeft(find.textContaining('הוספה ל-Dock')).dy;
    final chrome = tester.getTopLeft(find.textContaining('סמל ההתקנה')).dy;
    expect(dock, lessThan(chrome));
  });

  testWidgets('fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester, FakeInstall(InstallOffer.native));
    await tester.tap(find.text('מחשב'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  group('classifyInstallEnvironment', () {
    InstallEnvironment env(String ua, {int touch = 0, bool prompt = false}) => classifyInstallEnvironment(userAgent: ua, maxTouchPoints: touch, hasPrompt: prompt);
    const iphoneSafari = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1';
    const iphoneChrome = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/130.0.0.0 Mobile/15E148 Safari/604.1';
    const ipadAsMac = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15';
    const pixel = 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36';
    const androidFirefox = 'Mozilla/5.0 (Android 14; Mobile; rv:130.0) Gecko/130.0 Firefox/130.0';
    const winChrome = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36';
    const winEdge = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36 Edg/130.0.0.0';
    const macSafari = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15';
    const macChrome = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36';
    const linuxFirefox = 'Mozilla/5.0 (X11; Linux x86_64; rv:130.0) Gecko/20100101 Firefox/130.0';

    test('iPhone Safari gets the steps', () {
      final e = env(iphoneSafari, touch: 5);
      expect((e.platform, e.browser, e.offer), (InstallPlatform.ios, InstallBrowser.safari, InstallOffer.manual));
    });
    test('iPhone Chrome gets nothing', () {
      final e = env(iphoneChrome, touch: 5);
      expect((e.platform, e.iosOtherBrowser, e.offer), (InstallPlatform.ios, true, InstallOffer.none));
    });
    test('an iPad that calls itself a Mac is iOS', () {
      expect(env(ipadAsMac, touch: 5).platform, InstallPlatform.ios);
      expect(env(ipadAsMac, touch: 0).platform, InstallPlatform.desktop);
    });
    test('Pixel Chrome: steps, or the native dialog once the prompt arrives', () {
      expect(env(pixel, touch: 5).offer, InstallOffer.manual);
      final e = env(pixel, touch: 5, prompt: true);
      expect((e.platform, e.browser, e.offer), (InstallPlatform.android, InstallBrowser.chromium, InstallOffer.native));
    });
    test('Android Firefox gets the steps', () {
      final e = env(androidFirefox, touch: 5);
      expect((e.platform, e.browser, e.offer), (InstallPlatform.android, InstallBrowser.other, InstallOffer.manual));
    });
    test('Windows Chrome and Edge: native only with the prompt', () {
      for (final ua in [winChrome, winEdge]) {
        expect((env(ua).platform, env(ua).browser, env(ua).offer), (InstallPlatform.desktop, InstallBrowser.chromium, InstallOffer.none));
        expect(env(ua, prompt: true).offer, InstallOffer.native);
      }
    });
    test('macOS Safari gets the Dock steps, macOS Chrome follows the prompt', () {
      expect((env(macSafari).browser, env(macSafari).offer), (InstallBrowser.safari, InstallOffer.manual));
      expect((env(macChrome).browser, env(macChrome).offer), (InstallBrowser.chromium, InstallOffer.none));
      expect(env(macChrome, prompt: true).offer, InstallOffer.native);
    });
    test('Linux Firefox gets nothing', () {
      expect((env(linuxFirefox).browser, env(linuxFirefox).offer), (InstallBrowser.other, InstallOffer.none));
    });
  });
}
