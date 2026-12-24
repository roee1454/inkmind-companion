import 'package:companion/app/display_look.dart';
import 'package:companion/app/theme_mode.dart';
import 'package:companion/features/auth/widgets/auth_scaffold.dart';
import 'package:companion/features/settings/screens/display_screen.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/settings/widgets/display_examples.dart';
import 'package:companion/features/settings/widgets/example_stage.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'settings_support.dart';

/// Tall enough for the whole page.
const _tall = Size(390, 3000);

Finder _group(String title) => find.ancestor(of: find.text(title), matching: find.byType(Column)).first;

/// The tile called [title] in the group called [group].
Finder _tile(String group, String title) => find.descendant(of: _group(group), matching: find.widgetWithText(AppExampleTile, title));

/// The way out of a full-size preview.
final _close = find.byWidgetPredicate((w) => w is AppIconButton && w.semanticLabel == 'סגירה');

Future<void> _wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 32) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

void main() {
  Future<ValueNotifier<DisplayLook>> open(WidgetTester tester, {DisplayLook? look, Size size = _tall}) async {
    final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.display, size: size);
    final notifier = h.container.read(displayLookProvider);
    if (look != null) notifier.value = look;
    await tester.pump();
    return notifier;
  }

  bool chosen(WidgetTester tester, String group, String title) => tester.widget<AppExampleTile>(_tile(group, title)).selected;

  group('on a computer', () {
    const desktop = Size(1440, 900);
    Finder tab(String label) => find.descendant(of: find.byType(AppTabs), matching: find.text(label));
    Future<void> openPart(WidgetTester tester, String label) async {
      await tester.tap(tab(label), warnIfMissed: false);
      await _wait(tester, 400);
    }

    testWidgets('the whole app and the theme stay at the top, over one of three parts at a time', (tester) async {
      await open(tester, size: desktop);
      expect(find.text('הבחירות נשמרות במכשיר הזה.'), findsOneWidget);
      void top() {
        expect(find.text('כל האפליקציה'), findsOneWidget);
        expect(find.text('ערכת נושא'), findsOneWidget);
        for (final part in DisplayScreen.parts) {
          expect(tab(part), findsOneWidget, reason: part);
        }
      }

      top();
      expect(find.text('תפריט הניווט'), findsOneWidget);
      expect(find.text('אייקונים'), findsOneWidget);
      expect(find.byType(AppExampleTile), findsNWidgets(4));

      await openPart(tester, 'רכיבים');
      top();
      expect(find.byType(AppExampleTile), findsNWidgets(InkLook.values.length + 1), reason: 'the four looks and the calm switch');
      expect(find.text('תפריט הניווט'), findsNothing);

      await openPart(tester, 'מסכי כניסה');
      top();
      expect(find.byType(AppExampleTile), findsNWidgets(InkLook.values.length));
      expect(button('צפייה בפתיחה'), findsOneWidget);
      expect(button('צפייה בכניסה'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no part needs scrolling in a usual window', (tester) async {
      await open(tester, size: desktop);
      for (final part in DisplayScreen.parts) {
        await openPart(tester, part);
        final list = tester.state<ScrollableState>(find.descendant(of: find.byType(DisplayScreen), matching: find.byType(Scrollable)).first);
        expect(list.position.maxScrollExtent, 0, reason: part);
      }
    });

    testWidgets('a choice made in one part is kept when another part is opened', (tester) async {
      final look = await open(tester, size: desktop);
      await tester.tap(_tile('תפריט הניווט', 'רגיל'));
      await _wait(tester, 400);
      await openPart(tester, 'רכיבים');
      await openPart(tester, 'תפריט ואייקונים');
      expect(chosen(tester, 'תפריט הניווט', 'רגיל'), isTrue);
      expect(look.value.navigation, NavLook.plain);
    });

    Finder tile(String title) => find.widgetWithText(AppExampleTile, title);

    testWidgets('the switch at the top moves the choice in the open part, and less motion goes on and off', (tester) async {
      final look = await open(tester, size: desktop);
      await openPart(tester, 'רכיבים');
      await tester.tap(find.descendant(of: find.byType(AppSegmentedControl).first, matching: find.text('עדין')));
      await _wait(tester, 400);
      expect(tester.widget<AppExampleTile>(tile('עדין')).selected, isTrue);
      expect(find.text('הדיו נמתח ונרגע, ומטפטף רק בכניסה.'), findsOneWidget);
      await tester.tap(tile('פחות תנועה'));
      await _wait(tester, 400);
      expect((look.value.components, look.value.calm), (InkLook.gentle, CalmScope.components));
      expect(tester.widget<AppSegmentedControl>(find.byType(AppSegmentedControl).first).selectedIndex, -1);
    });

    testWidgets('the menu and the sign-in are a phone\'s in their examples, the components are the computer\'s', (tester) async {
      await open(tester, size: desktop);
      Desk deskOf(Finder at) => Desk.of(tester.element(at.first));
      expect(deskOf(find.byType(AppBottomNav)), Desk.none);
      await openPart(tester, 'רכיבים');
      expect(deskOf(find.byType(AppFilterTabs)), Desk.page);
      // Without ink the chosen filter stands on a plain pill, as wide as the filter.
      final plain = find.descendant(of: find.byWidgetPredicate((w) => w is ComponentsExample && w.id == InkLook.none), matching: find.byType(AppFilterTabs));
      final pill = find.descendant(of: plain, matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.child is SizedBox));
      expect(tester.getSize(pill).width, closeTo((tester.getSize(plain).width - 8) / 3, 1));
      await openPart(tester, 'מסכי כניסה');
      expect(deskOf(find.byType(AuthScaffold)), Desk.none);
      await tester.tap(tile('חי'));
      await _wait(tester, 4000);
      final app = find.byType(AppShow);
      expect(deskOf(find.descendant(of: app, matching: find.byType(AppTopBar))), Desk.none);
    });

    testWidgets('a tile is chosen with the keyboard, and its example plays at once', (tester) async {
      final look = await open(tester, size: desktop);
      Focus.of(tester.element(find.descendant(of: _tile('תפריט הניווט', 'רגיל'), matching: find.text('רגיל')))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _wait(tester, 800);
      expect(look.value.navigation, NavLook.plain);
      expect(tester.stateList<ExampleGroupState>(find.byType(ExampleGroup)).first.playing, NavLook.plain);
      // The next stop is the next tile, not something inside the example.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final tileNow = FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<AppExampleTile>();
      expect(tileNow?.title, 'דיו');
      expect(FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<AppBottomNav>(), isNull);
    });

    testWidgets('fits every width of a computer, in every part', (tester) async {
      for (final size in const [Size(1024, 700), Size(1100, 768), Size(1280, 720), Size(1920, 1080)]) {
        await open(tester, size: size, look: const DisplayLook(components: InkLook.none, signIn: InkLook.gentle, calm: CalmScope.components));
        for (final part in DisplayScreen.parts) {
          await openPart(tester, part);
          expect(tester.takeException(), isNull, reason: '$size $part');
        }
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets('a phone has no tabs: the whole page is one list', (tester) async {
    await open(tester);
    expect(find.byType(AppTabs), findsNothing);
    for (final title in ['כל האפליקציה', 'תפריט הניווט', 'אייקונים', 'רכיבים', 'מסכי כניסה', 'צבעים']) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
  });

  group('choosing', () {
    testWidgets('every group has its looks and starts on the lively one, in ink', (tester) async {
      await open(tester);
      for (final group in ['רכיבים', 'מסכי כניסה']) {
        for (final look in InkLook.values) {
          expect(chosen(tester, group, look.label), look == InkLook.lively, reason: '$group ${look.label}');
        }
      }
      for (final group in ['תפריט הניווט', 'אייקונים']) {
        expect((chosen(tester, group, 'רגיל'), chosen(tester, group, 'דיו')), (false, true), reason: group);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tile changes its own part only', (tester) async {
      final look = await open(tester);
      await tester.tap(_tile('תפריט הניווט', 'רגיל'));
      await tester.pump();
      expect(look.value, const DisplayLook(navigation: NavLook.plain));
      await tester.tap(_tile('אייקונים', 'רגיל'));
      await tester.pump();
      expect(look.value, const DisplayLook(navigation: NavLook.plain, icons: IconLook.regular));
      await tester.tap(_tile('רכיבים', 'ללא דיו'));
      await tester.pump();
      await tester.tap(_tile('מסכי כניסה', 'עדין'));
      await tester.pump();
      expect((look.value.components, look.value.signIn), (InkLook.none, InkLook.gentle));
      expect(find.text('בחירה אישית: רכיבים ללא דיו, כניסה עדין.'), findsOneWidget);
    });

    testWidgets('less motion is added to the look the components have, and taken off again', (tester) async {
      final look = await open(tester);
      await tester.tap(_tile('רכיבים', 'ללא דיו'));
      await tester.pump();
      await tester.tap(_tile('רכיבים', 'פחות תנועה'));
      await tester.pump();
      expect((look.value.components, look.value.calm), (InkLook.none, CalmScope.components));
      expect(chosen(tester, 'רכיבים', 'פחות תנועה'), isTrue);
      await tester.tap(_tile('רכיבים', 'פחות תנועה'));
      await tester.pump();
      expect(look.value.calm, CalmScope.nothing);
    });

    testWidgets('the switch at the top sets the components and the sign-in, and shows nothing for a mix', (tester) async {
      final look = await open(tester);
      final top = find.byType(AppSegmentedControl).first;
      await tester.tap(find.descendant(of: top, matching: find.text('עדין')));
      await tester.pump();
      expect((look.value.components, look.value.signIn), (InkLook.gentle, InkLook.gentle));
      await tester.tap(find.descendant(of: top, matching: find.text('פחות תנועה')));
      await tester.pump();
      expect(look.value.whole, WholeLook.calm);
      expect(find.text('הכול עומד במקום. המראה שבחרתם למטה נשאר.'), findsOneWidget);
      expect(find.textContaining('בלי תזוזה'), findsOneWidget);
      await tester.tap(_tile('רכיבים', 'חי'));
      await tester.pump();
      expect(tester.widget<AppSegmentedControl>(top).selectedIndex, -1);
    });

    testWidgets('light or dark is chosen here too', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.display, size: _tall);
      await tester.tap(find.text('לילה'));
      await tester.pump();
      expect(h.container.read(themeModeProvider).value, ThemeMode.dark);
    });

    testWidgets('a device that asks for less motion gets it until someone chooses', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final look = await open(tester);
      expect(find.text('המכשיר ביקש פחות תנועה, ולכן הכול עומד במקום.'), findsOneWidget);
      await tester.tap(_tile('אייקונים', 'רגיל'));
      await tester.pump();
      expect(look.value.calm, isNull);
      await tester.tap(find.descendant(of: find.byType(AppSegmentedControl).first, matching: find.text('חי')));
      await tester.pump();
      expect(look.value.calm, CalmScope.nothing);
      expect(find.text('הדיו נמתח, מטפטף ונשפך.'), findsOneWidget);
    });

    testWidgets('a screen reader hears one choice per tile, with its state, and nothing of the examples', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(
        tester.getSemantics(_tile('רכיבים', 'חי')),
        matchesSemantics(
          label: 'חי\nהדיו גם מטפטף',
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(find.bySemanticsLabel('שמירה'), findsNothing);
      semantics.dispose();
    });

    testWidgets('fits a small phone, a tablet and the pane of a computer', (tester) async {
      for (final size in const [Size(320, 3200), Size(616, 2800), Size(900, 2800), Size(1280, 2600)]) {
        await open(tester, size: size);
        expect(tester.takeException(), isNull, reason: '$size');
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('the examples', () {
    ({int index, bool plain}) nav(WidgetTester tester, NavLook look) {
      final bar = tester.widget<AppBottomNav>(find.descendant(of: find.byWidgetPredicate((w) => w is NavigationExample && w.id == look), matching: find.byType(AppBottomNav)));
      return (index: bar.index, plain: look == NavLook.plain);
    }

    testWidgets('are the real components in the look each tile stands for', (tester) async {
      await open(tester);
      for (final look in InkLook.values) {
        final example = find.byWidgetPredicate((w) => w is ComponentsExample && w.id == look);
        final inside = tester.element(find.descendant(of: example, matching: find.byType(AppFilterTabs)));
        expect(DisplayScope.of(inside).components, look);
        final page = find.descendant(of: find.byWidgetPredicate((w) => w is SignInExample && w.id == look), matching: find.byType(AuthScaffold));
        expect(DisplayScope.of(tester.element(page)).signIn, look);
      }
      final calm = find.descendant(of: find.byWidgetPredicate((w) => w is ComponentsExample && w.id == 'calm'), matching: find.byType(AppFilterTabs));
      expect(MediaQuery.disableAnimationsOf(tester.element(calm)), isTrue);
    });

    testWidgets('play by themselves, the chosen one first', (tester) async {
      await open(tester);
      await _wait(tester, 1400);
      expect(nav(tester, NavLook.ink).index, 2);
      expect(nav(tester, NavLook.plain).index, 0);
      // Its script ends where it began.
      await _wait(tester, 5600);
      expect(nav(tester, NavLook.ink).index, 0);
    });

    List<ExampleGroupState> groups(WidgetTester tester) => tester.stateList<ExampleGroupState>(find.byType(ExampleGroup)).toList();

    testWidgets('never two at a time on the whole page, and every group has its turn', (tester) async {
      await open(tester);
      final all = groups(tester), played = [for (final _ in all) <Object>[]];
      expect(all.length, greaterThan(1));
      for (var t = 0; t < 45000; t += 100) {
        await tester.pump(const Duration(milliseconds: 100));
        final now = [for (final group in all) group.playing];
        expect(now.nonNulls.length, lessThanOrEqualTo(1), reason: 'after $t ms');
        for (final (i, id) in now.indexed) {
          if (id != null && (played[i].isEmpty || played[i].last != id)) played[i].add(id);
        }
      }
      // The icons hold still.
      expect([for (final ids in played) ids.length > 1], [true, false, true, true], reason: '$played');
      expect(played.first.take(2), [NavLook.ink, NavLook.plain]);
    });

    testWidgets('hold still while the page is scrolled, and go on where they were', (tester) async {
      await open(tester, size: const Size(390, 844));
      await _wait(tester, 1000);
      final playing = groups(tester).map((g) => g.playing).nonNulls.single;
      final finger = await tester.startGesture(const Offset(195, 700));
      await finger.moveBy(const Offset(0, -30));
      await finger.moveBy(const Offset(0, -10));
      await tester.pump();
      final was = nav(tester, NavLook.ink).index;
      for (var i = 0; i < 60; i++) {
        await finger.moveBy(Offset(0, i.isEven ? -1 : 1));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(groups(tester).map((g) => g.playing).nonNulls.single, playing);
      expect(nav(tester, NavLook.ink).index, was);
      await finger.up();
      await _wait(tester, 6000);
      expect(groups(tester).map((g) => g.playing).nonNulls, isNot([playing]));
      expect(tester.takeException(), isNull);
    });

    testWidgets('one that is tapped plays at once', (tester) async {
      await open(tester);
      await tester.tap(_tile('תפריט הניווט', 'רגיל'));
      await _wait(tester, 800);
      expect(nav(tester, NavLook.plain).index, 2);
      expect(nav(tester, NavLook.ink).index, 0);
    });

    testWidgets('signing in shows the app, and then the page is there again', (tester) async {
      await open(tester);
      final example = find.byWidgetPredicate((w) => w is SignInExample && w.id == InkLook.lively);
      Finder inside(Type type) => find.descendant(of: example, matching: find.byType(type));
      expect(inside(AuthScaffold), findsOneWidget);
      await tester.tap(_tile('מסכי כניסה', 'חי'));
      await _wait(tester, 4000);
      expect(inside(AppShow), findsOneWidget);
      expect(inside(AuthScaffold), findsNothing);
      await _wait(tester, 2400);
      expect(inside(AuthScaffold), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('give no haptics and are not touched by a finger', (tester) async {
      final felt = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') felt.add('${call.arguments}');
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      final look = await open(tester);
      await _wait(tester, 4000);
      expect(felt, isEmpty);
      // On a filter inside the example: the tile is chosen, the filter is not.
      final tabs = find.descendant(of: _tile('רכיבים', 'רגיל'), matching: find.byType(AppFilterTabs));
      await tester.tapAt(tester.getTopLeft(tabs) + const Offset(20, 20));
      await tester.pump();
      expect(look.value.components, InkLook.regular);
      expect(tester.widget<AppFilterTabs>(tabs).index, 0);
    });

    testWidgets('with less motion the ones that move wait to be chosen', (tester) async {
      await open(tester, look: const DisplayLook(calm: CalmScope.everything));
      bool quiet(Object id) => tester.widget<ComponentsExample>(find.byWidgetPredicate((w) => w is ComponentsExample && w.id == id)).quiet;
      expect([for (final look in InkLook.values) quiet(look)], [false, false, true, true]);
      expect(quiet('calm'), isFalse);
    });

    testWidgets('stop while the full-size preview is open', (tester) async {
      await open(tester);
      await _wait(tester, 1400);
      await tester.tap(button('צפייה בכניסה'));
      await _wait(tester, 100);
      final was = nav(tester, NavLook.ink).index;
      await _wait(tester, 2500);
      expect((nav(tester, NavLook.ink).index, nav(tester, NavLook.plain).index), (was, 0));
      expect(groups(tester).map((g) => g.playing).nonNulls, isEmpty);
      await tester.tap(_close);
      await _wait(tester, 2800);
      expect(groups(tester).map((g) => g.playing).nonNulls, hasLength(1));
    });
  });

  group('at full size', () {
    const phone = Size(390, 844);

    Future<void> watch(WidgetTester tester, String label, {DisplayLook? look}) async {
      await open(tester, look: look, size: phone);
      await tester.scrollUntilVisible(button(label), 400, scrollable: find.byType(Scrollable).first);
      await tester.tap(button(label));
      await _wait(tester, 400);
    }

    for (final look in const [
      DisplayLook(),
      DisplayLook(signIn: InkLook.gentle),
      DisplayLook(signIn: InkLook.regular),
      DisplayLook(signIn: InkLook.none, navigation: NavLook.plain),
      DisplayLook(calm: CalmScope.everything),
    ]) {
      final name = look.signInCalm ? 'less motion' : look.signIn.name;
      for (final label in ['צפייה בפתיחה', 'צפייה בכניסה']) {
        testWidgets('$label ends in the app and goes back by itself: $name', (tester) async {
          await watch(tester, label, look: look);
          final app = find.descendant(of: find.byType(Overlay), matching: find.byType(AppShow));
          bool full() => tester.widgetList(app).isNotEmpty && app.evaluate().any((e) => e.size == phone);
          for (var i = 0; i < 20 && !full(); i++) {
            await _wait(tester, 320);
          }
          expect(full(), isTrue);
          for (var i = 0; i < 30 && full(); i++) {
            await _wait(tester, 320);
          }
          expect(full(), isFalse);
          expect(button(label), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final label in ['צפייה בפתיחה', 'צפייה בכניסה']) {
      testWidgets('$label fills a computer\'s window and ends in the side navigation', (tester) async {
        const window = Size(1440, 3000);
        await open(tester, size: window);
        await tester.tap(find.descendant(of: find.byType(AppTabs), matching: find.text('מסכי כניסה')), warnIfMissed: false);
        await _wait(tester, 400);
        await tester.tap(button(label));
        await _wait(tester, 400);
        final app = find.byType(AppShow);
        bool full() => app.evaluate().any((e) => e.size == window);
        for (var i = 0; i < 20 && !full(); i++) {
          await _wait(tester, 320);
        }
        expect(full(), isTrue);
        expect(find.descendant(of: app, matching: find.byType(SideNavigation)), findsOneWidget);
        for (var i = 0; i < 40 && full(); i++) {
          await _wait(tester, 320);
        }
        expect(full(), isFalse);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('stays when the app in it is touched, until it is closed', (tester) async {
      await watch(tester, 'צפייה בכניסה', look: const DisplayLook(signIn: InkLook.none));
      await tester.tap(googleButton('התחברות עם Google').last);
      await _wait(tester, 400);
      await tester.tap(find.text('יומן').last);
      await _wait(tester, 4000);
      expect(_close, findsOneWidget);
      await tester.tap(_close);
      await _wait(tester, 400);
      expect(_close, findsNothing);
    });
  });

  testWidgets('the settings list says what is chosen and opens the page', (tester) async {
    final h = await pumpSettings(tester, FakeSettingsRepository());
    await tester.scrollUntilVisible(find.text('תצוגה'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('חי'), findsOneWidget);
    h.container.read(displayLookProvider).value = const DisplayLook(calm: CalmScope.everything);
    await tester.pump();
    expect(find.text('פחות תנועה'), findsOneWidget);
  });
}
