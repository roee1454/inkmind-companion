import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show CustomSemanticsAction, SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Two rows on a phone, 390 wide, which say what was done to them.
Future<List<String>> _rows(WidgetTester tester, {InkLook look = InkLook.lively, CalmScope calm = CalmScope.nothing}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final did = <String>[];
  Widget row(String name) => AppPullRow(
    key: ValueKey(name),
    left: [
      PullAction(label: 'נקרא', icon: AppIcons.markRead, early: true, onDone: () => did.add('$name read')),
      PullAction(label: 'הצמדה', icon: AppIcons.pin, onDone: () => did.add('$name pin')),
    ],
    right: [PullAction(label: 'לארכיון', icon: AppIcons.archive, leaves: true, onDone: () => did.add('$name archive'))],
    child: AppListRow(title: name, onTap: () => did.add('$name open')),
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (_, app) => DisplayScope(
        look: DisplayLook(components: look, calm: calm),
        child: app!,
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: PullGroup(child: ListView(children: [row('דנה'), row('יוסי'), const SizedBox(height: 2000)])),
        ),
      ),
    ),
  );
  return did;
}

/// Pulls the row [name] by [dx] in small steps, slowly enough that letting go is not a throw.
Future<TestGesture> _pull(WidgetTester tester, String name, double dx, {double? from}) async {
  final row = tester.getRect(find.byKey(ValueKey(name)));
  final finger = await tester.startGesture(Offset(from ?? (dx < 0 ? 340 : 50), row.center.dy));
  for (var i = 0; i < 20; i++) {
    await finger.moveBy(Offset(dx / 20, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pump(const Duration(milliseconds: 200));
  return finger;
}

/// Lets go after resting, and waits until everything stands.
Future<void> _release(WidgetTester tester, TestGesture finger) async {
  await finger.up();
  await tester.pumpAndSettle();
}

double _left(WidgetTester tester, String name) => tester.getTopLeft(find.descendant(of: find.byKey(ValueKey(name)), matching: find.byType(AppListRow))).dx;

void main() {
  testWidgets('a short pull closes again and does nothing', (tester) async {
    final did = await _rows(tester);
    final finger = await _pull(tester, 'דנה', -60);
    expect(_left(tester, 'דנה'), lessThan(-20));
    await _release(tester, finger);
    expect(_left(tester, 'דנה'), 0);
    expect(did, isEmpty);
  });

  testWidgets('a longer one stays open on its two actions, and a tap does one of them', (tester) async {
    final did = await _rows(tester);
    await _release(tester, await _pull(tester, 'דנה', -150));
    expect(_left(tester, 'דנה'), -2 * AppPullRow.button);
    expect(did, isEmpty);
    await tester.tap(find.text('הצמדה'));
    await tester.pumpAndSettle();
    expect(did, ['דנה pin']);
    expect(_left(tester, 'דנה'), 0);
  });

  testWidgets('a full pull does the first action of its side, once', (tester) async {
    final did = await _rows(tester);
    await _release(tester, await _pull(tester, 'דנה', -280));
    expect(did, ['דנה read']);
    expect(_left(tester, 'דנה'), 0);
  });

  testWidgets('pulled back from the full pull, it does nothing', (tester) async {
    final did = await _rows(tester);
    final finger = await _pull(tester, 'דנה', -280);
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(12, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await _release(tester, finger);
    expect(did, isEmpty);
    expect(_left(tester, 'דנה'), 0);
  });

  testWidgets('to the right the row leaves, and its place closes before it is done', (tester) async {
    final did = await _rows(tester);
    final below = tester.getTopLeft(find.byKey(const ValueKey('יוסי'))).dy;
    final finger = await _pull(tester, 'דנה', 280);
    await finger.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(did, isEmpty);
    // The clock moves by a frame at a time.
    var closed = below;
    for (var i = 0; i < 60 && did.isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (did.isEmpty) closed = tester.getTopLeft(find.byKey(const ValueKey('יוסי'))).dy;
    }
    expect(did, ['דנה archive']);
    expect(closed, lessThan(below / 3));
    await tester.pumpAndSettle();
  });

  testWidgets('one row is open at a time, and scrolling closes it', (tester) async {
    await _rows(tester);
    await _release(tester, await _pull(tester, 'דנה', -150));
    await _release(tester, await _pull(tester, 'יוסי', -150));
    expect(_left(tester, 'דנה'), 0);
    expect(_left(tester, 'יוסי'), lessThan(0));
    await tester.dragFrom(const Offset(200, 600), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(_left(tester, 'יוסי'), 0);
  });

  testWidgets('a tap on an open row closes it and does not open the conversation', (tester) async {
    final did = await _rows(tester);
    await _release(tester, await _pull(tester, 'דנה', -150));
    await tester.tapAt(Offset(60, tester.getCenter(find.byKey(const ValueKey('דנה'))).dy));
    await tester.pumpAndSettle();
    expect(did, isEmpty);
    expect(_left(tester, 'דנה'), 0);
    await tester.tap(find.text('דנה'));
    await tester.pumpAndSettle();
    expect(did, ['דנה open']);
  });

  testWidgets('while a row is open, a tap on another one closes it and opens nothing', (tester) async {
    final did = await _rows(tester);
    await _release(tester, await _pull(tester, 'דנה', -150));
    await tester.tap(find.text('יוסי'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(did, isEmpty);
    expect(_left(tester, 'דנה'), 0);
    await tester.tap(find.text('יוסי'));
    await tester.pumpAndSettle();
    expect(did, ['יוסי open']);
  });

  testWidgets('an open row that is taken away leaves the others working', (tester) async {
    final did = <String>[];
    Future<void> show(List<String> names) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: PullGroup(
              child: Column(
                children: [
                  for (final n in names)
                    AppPullRow(
                      key: ValueKey(n),
                      left: [PullAction(label: 'נקרא', icon: AppIcons.markRead, onDone: () {})],
                      child: AppListRow(title: n, onTap: () => did.add(n)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await show(['דנה', 'יוסי']);
    final finger = await tester.startGesture(tester.getCenter(find.text('דנה')));
    await finger.moveBy(const Offset(-60, 0));
    await finger.moveBy(const Offset(-60, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await finger.up();
    await tester.pumpAndSettle();
    await show(['יוסי']);
    await tester.pumpAndSettle();
    await tester.tap(find.text('יוסי'));
    await tester.pumpAndSettle();
    expect(did, ['יוסי']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sides of the screen belong to the phone\'s own back', (tester) async {
    await _rows(tester);
    final finger = await _pull(tester, 'דנה', -150, from: 382);
    expect(_left(tester, 'דנה'), 0);
    await _release(tester, finger);
  });

  testWidgets('a mouse pulls nothing', (tester) async {
    await _rows(tester);
    final mouse = await tester.startGesture(tester.getCenter(find.text('דנה')), kind: PointerDeviceKind.mouse);
    await mouse.moveBy(const Offset(-200, 0));
    await tester.pump();
    expect(_left(tester, 'דנה'), 0);
    await mouse.up();
    await tester.pumpAndSettle();
  });

  for (final look in InkLook.values) {
    testWidgets('it works the same in the look "${look.name}"', (tester) async {
      final did = await _rows(tester, look: look);
      await _release(tester, await _pull(tester, 'דנה', -280));
      expect(did, ['דנה read']);
      await _release(tester, await _pull(tester, 'יוסי', 280));
      expect(did, ['דנה read', 'יוסי archive']);
    });
  }

  testWidgets('with less motion it stands where the finger puts it, and nothing moves once it is let go', (tester) async {
    final did = await _rows(tester, calm: CalmScope.components);
    final finger = await _pull(tester, 'דנה', -280);
    await finger.up();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(did, ['דנה read']);
    expect(_left(tester, 'דנה'), 0);
    await tester.pumpAndSettle();
  });

  testWidgets('a screen reader is offered every action by name', (tester) async {
    final handle = tester.ensureSemantics();
    final did = await _rows(tester);
    final node = tester.getSemantics(find.byKey(const ValueKey('דנה')));
    final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
    owner.performAction(node.id, SemanticsAction.customAction, CustomSemanticsAction.getIdentifier(const CustomSemanticsAction(label: 'לארכיון')));
    await tester.pumpAndSettle();
    expect(did, ['דנה archive']);
    handle.dispose();
  });
}
