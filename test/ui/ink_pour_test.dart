import 'dart:math' as math;
import 'dart:typed_data';

import 'package:companion/app/launch_loader.dart';
import 'package:companion/features/auth/widgets/auth_scaffold.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The ink of the sign-in screens and of the opening: what each look shows, and how the lively one runs into the
/// navigation.
const _phone = Size(390, 844);
const _items = [
  AppNavItem(icon: AppIcons.chat, label: 'שיחות'),
  AppNavItem(icon: AppIcons.calendar, label: 'יומן'),
  AppNavItem(icon: AppIcons.more, label: 'עוד'),
];

Widget _host(Widget child, DisplayLook look, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.light,
  builder: (_, app) => RepaintBoundary(key: _screen, child: DisplayScope(look: look, child: app!)),
  home: Directionality(textDirection: TextDirection.rtl, child: child),
);

DisplayLook _look(InkLook signIn, {bool calm = false, NavLook navigation = NavLook.ink}) =>
    DisplayLook(signIn: signIn, navigation: navigation, calm: calm ? CalmScope.everything : CalmScope.nothing);

Widget _app(GlobalKey navigation) => Scaffold(
  extendBody: true,
  body: const Center(child: Text('האפליקציה')),
  bottomNavigationBar: AppBottomNav(key: navigation, items: _items, index: 0, onChanged: (_) {}),
);

void _size(WidgetTester tester, [Size size = _phone]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

final _screen = GlobalKey();

/// How much the foot of the screen changes with each frame, for [frames] frames.
Future<List<double>> _changes(WidgetTester tester, int frames) async {
  final changes = <double>[];
  Uint8List? was;
  for (var i = 0; i <= frames; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    final layer = (_screen.currentContext!.findRenderObject()! as RenderRepaintBoundary).debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(Rect.fromLTWH(0, _phone.height - 204, _phone.width, 204), pixelRatio: 0.5);
      final now = (await image.toByteData())!.buffer.asUint8List();
      image.dispose();
      if (was case final was?) {
        var sum = 0;
        for (var k = 0; k < now.length; k += 4) {
          sum += (now[k] - was[k]).abs();
        }
        changes.add(sum / (now.length / 4));
      }
      was = now;
    });
  }
  return changes;
}

/// In a movement a frame changes about as much as the one before it or the one after it. One that changes far more than
/// both is a jump.
void _expectNoJump(List<double> changes) {
  expect(changes.reduce(math.max), greaterThan(3), reason: 'something moves');
  for (var i = 1; i < changes.length - 1; i++) {
    expect(changes[i], lessThan(1.6 * math.max(changes[i - 1], changes[i + 1]) + 0.8), reason: 'frame $i of ${changes.map((c) => c.toStringAsFixed(1)).join(' ')}');
  }
}

void main() {
  group('a sign-in page', () {
    Widget page() => AuthScaffold(
      title: 'כניסה לסטודיו',
      subtitle: 'נכנסים עם חשבון Google.',
      actions: [GoogleSignInButton(onPressed: () {})],
    );

    for (final look in InkLook.values) {
      for (final calm in [false, true]) {
        testWidgets('${look.name}${calm ? ' with less motion' : ''} says the same, on a phone and on a computer', (tester) async {
          for (final size in const [_phone, Size(1280, 800), Size(320, 480)]) {
            _size(tester, size);
            await tester.pumpWidget(_host(page(), _look(look, calm: calm)));
            await _wait(tester, 300);
            expect(find.text('כניסה לסטודיו'), findsOneWidget);
            expect(find.byType(GoogleSignInButton).hitTestable(), findsOneWidget, reason: '$size');
            expect(find.byKey(AuthScaffold.ink), look.hasInk ? findsOneWidget : findsNothing);
            expect(tester.takeException(), isNull, reason: '$size');
            await tester.pumpWidget(const SizedBox());
          }
        });
      }
    }

    testWidgets('moves by itself only in the looks that flow, and never with less motion', (tester) async {
      _size(tester);
      Future<bool> alive(DisplayLook look) async {
        await tester.pumpWidget(_host(page(), look));
        await _wait(tester, 3000);
        final moving = tester.hasRunningAnimations;
        await tester.pumpWidget(const SizedBox());
        return moving;
      }

      for (final look in InkLook.values) {
        expect(await alive(_look(look)), look.flows, reason: look.name);
        expect(await alive(_look(look, calm: true)), isFalse, reason: '${look.name}, less motion');
      }
      // Less motion among the components says nothing about the sign-in.
      expect(await alive(const DisplayLook(calm: CalmScope.components)), isTrue);
    });

    testWidgets('comes to rest when nobody touches it, and wakes up under a finger', (tester) async {
      _size(tester);
      await tester.pumpWidget(_host(page(), _look(InkLook.lively)));
      await _wait(tester, 40000);
      expect(tester.hasRunningAnimations, isFalse);
      await tester.tapAt(const Offset(195, 200));
      await tester.pump(const Duration(milliseconds: 32));
      expect(tester.hasRunningAnimations, isTrue);
    });
  });

  group('the pour', () {
    final pour = GlobalKey<InkPourState>(), navigation = GlobalKey();

    Future<({List<String> told, ValueNotifier<bool> signedIn})> signIn(WidgetTester tester, DisplayLook look, {ThemeData? theme, ValueGetter<bool>? ready}) async {
      _size(tester);
      final told = <String>[], signedIn = ValueNotifier(false);
      addTearDown(signedIn.dispose);
      await tester.pumpWidget(
        _host(
          InkPour(
            key: pour,
            target: (space) => AppBottomNav.placeIn(space, key: navigation),
            ready: ready,
            onCovered: () => told.add('covered'),
            onDone: () => told.add('done'),
            child: ValueListenableBuilder(
              valueListenable: signedIn,
              builder: (_, on, _) => on ? _app(navigation) : const AuthScaffold(title: 'כניסה', subtitle: ''),
            ),
          ),
          look,
          theme: theme,
        ),
      );
      await _wait(tester, 400);
      return (told: told, signedIn: signedIn);
    }

    for (final nav in NavLook.values) {
      testWidgets('covers the page that leaves, uncovers the next one and is over: ${nav.name} navigation', (tester) async {
        final s = await signIn(tester, _look(InkLook.lively, navigation: nav), theme: nav == NavLook.ink ? AppTheme.dark : null);
        s.signedIn.value = true;
        expect(pour.currentState!.pour(), isTrue);
        await _wait(tester, 100);
        // Under the picture of the page that left, the next one cannot be touched yet.
        expect(find.text('האפליקציה').hitTestable(), findsNothing);
        await _wait(tester, 800);
        expect(s.told, ['covered']);
        await _wait(tester, 2500);
        expect(s.told, ['covered', 'done']);
        expect(pour.currentState!.running, isFalse);
        expect(find.text('האפליקציה').hitTestable(), findsOneWidget);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('turns into the navigation without a jump', (tester) async {
      final s = await signIn(tester, _look(InkLook.lively));
      s.signedIn.value = true;
      expect(pour.currentState!.pour(), isTrue);
      _expectNoJump(await _changes(tester, 160));
    });

    testWidgets('the ink waits for a page that is still loading, but not for ever', (tester) async {
      for (final (wait, uncovered) in const [(640, 700), (9000, 1500)]) {
        var ready = false;
        final s = await signIn(tester, _look(InkLook.lively), ready: () => ready);
        s.signedIn.value = true;
        expect(pour.currentState!.pour(), isTrue);
        await _wait(tester, 760);
        expect(s.told, isEmpty);
        var waited = 0;
        while (s.told.isEmpty) {
          if (waited >= wait) ready = true;
          await _wait(tester, 16);
          waited += 16;
        }
        expect(waited, lessThanOrEqualTo(uncovered));
        await _wait(tester, 2600);
        expect(s.told, ['covered', 'done']);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('there is nothing to pour in the looks that hold still', (tester) async {
      for (final look in [_look(InkLook.none), _look(InkLook.regular), _look(InkLook.lively, calm: true)]) {
        await signIn(tester, look);
        expect(pour.currentState!.pour(), isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a second one does not start while the first runs', (tester) async {
      final s = await signIn(tester, _look(InkLook.lively));
      s.signedIn.value = true;
      expect(pour.currentState!.pour(), isTrue);
      await _wait(tester, 100);
      expect(pour.currentState!.pour(), isFalse);
      await _wait(tester, 3200);
    });
  });

  group('where the ink runs to', () {
    testWidgets('is the chosen item of the island, or of the plain bar', (tester) async {
      _size(tester);
      final navigation = GlobalKey();
      for (final nav in NavLook.values) {
        await tester.pumpWidget(_host(_app(navigation), _look(InkLook.lively, navigation: nav)));
        await tester.pump();
        final space = tester.renderObject<RenderBox>(find.byType(MaterialApp));
        final target = AppBottomNav.placeIn(space, key: navigation)!;
        final item = tester.getCenter(find.text('שיחות'));
        expect(target.island, nav == NavLook.ink);
        expect(target.mark.dx, closeTo(item.dx, 1));
        expect(target.box.contains(target.mark), isTrue);
      }
      await tester.pumpWidget(_host(const SizedBox(), _look(InkLook.lively)));
      expect(AppBottomNav.placeIn(tester.renderObject<RenderBox>(find.byType(MaterialApp)), key: navigation), isNull);
    });
  });

  group('the loading screen after the opening', () {
    Future<List<String>> launch(WidgetTester tester, DisplayLook look, {required ValueNotifier<bool> video, bool Function()? loading, Size size = _phone}) async {
      _size(tester, size);
      final told = <String>[];
      final navigation = GlobalKey();
      await tester.pumpWidget(
        _host(
          LaunchLoader(
            videoDone: video,
            loading: loading ?? () => false,
            target: (space) => AppBottomNav.placeIn(space, key: navigation),
            onGone: () => told.add('gone'),
            child: _app(navigation),
          ),
          look,
        ),
      );
      await tester.pump();
      return told;
    }

    for (final look in InkLook.values) {
      for (final calm in [false, true]) {
        testWidgets('${look.name}${calm ? ' with less motion' : ''}: gives way to the app', (tester) async {
          final video = ValueNotifier(false);
          addTearDown(video.dispose);
          final told = await launch(tester, _look(look, calm: calm), video: video);
          await _wait(tester, 400);
          expect(find.byType(AppLoader), look.hasInk ? findsOneWidget : findsNothing);
          expect(told, isEmpty);
          video.value = true;
          await _wait(tester, 4800);
          expect(told, ['gone']);
          expect(find.byType(AppLoader), findsNothing);
          expect(find.text('האפליקציה').hitTestable(), findsOneWidget);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('its pool turns into the navigation without a jump', (tester) async {
      final video = ValueNotifier(true);
      addTearDown(video.dispose);
      final told = await launch(tester, _look(InkLook.lively), video: video);
      _expectNoJump(await _changes(tester, 310));
      expect(told, ['gone']);
    });

    testWidgets('its drops go on falling until the app has loaded', (tester) async {
      final video = ValueNotifier(false);
      addTearDown(video.dispose);
      var loading = true;
      final told = await launch(tester, _look(InkLook.lively), video: video, loading: () => loading);
      video.value = true;
      await _wait(tester, 6000);
      expect(find.byType(AppLoader), findsOneWidget);
      loading = false;
      await _wait(tester, 3200);
      expect(told, ['gone']);
    });

    testWidgets('a loading page of the app holds it while it is shown', (tester) async {
      expect(AppLoadingPage.shown, isFalse);
      await tester.pumpWidget(_host(const AppLoadingPage(), _look(InkLook.gentle)));
      expect(AppLoadingPage.shown, isTrue);
      await tester.pumpWidget(const SizedBox());
      expect(AppLoadingPage.shown, isFalse);
    });

    testWidgets('on a computer, with no bottom navigation, the ink drains away', (tester) async {
      _size(tester, const Size(1280, 800));
      final video = ValueNotifier(true);
      addTearDown(video.dispose);
      final told = <String>[];
      await tester.pumpWidget(
        _host(
          LaunchLoader(videoDone: video, loading: () => false, target: (_) => null, onGone: () => told.add('gone'), child: const Scaffold()),
          _look(InkLook.lively),
        ),
      );
      await _wait(tester, 4800);
      expect(told, ['gone']);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });
  });
}
