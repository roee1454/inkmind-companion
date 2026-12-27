import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Something to hold near [at] of a phone, with a menu and with emoji.
Future<List<String>> _page(WidgetTester tester, {Alignment at = Alignment.center, double height = 60, bool emoji = true, bool twice = true, String? picked}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final did = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Align(
            alignment: at,
            child: AppLift(
              twice: twice,
              entries: () => [
                AppMenuEntry(label: 'תשובה', icon: AppIcons.reply, onSelected: () => did.add('answer')),
                AppMenuEntry(label: 'העתקת הטקסט', icon: AppIcons.copy, onSelected: () => did.add('copy')),
              ],
              reactions: emoji ? () => LiftReactions(picked: picked, more: LiftReactions.all, onPick: (e) => did.add('emoji $e')) : null,
              child: SizedBox(width: 200, height: height, child: const Text('הודעה')),
            ),
          ),
        ),
      ),
    ),
  );
  return did;
}

Future<void> _hold(WidgetTester tester) async {
  final finger = await tester.startGesture(tester.getCenter(find.text('הודעה').first));
  await tester.pump(AppLift.hold + const Duration(milliseconds: 20));
  await finger.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('held, it opens its menu and the emoji; choosing closes them and does it', (tester) async {
    final did = await _page(tester);
    await _hold(tester);
    expect(find.text('תשובה'), findsOneWidget);
    expect(find.text('👍'), findsOneWidget);
    await tester.tap(find.text('העתקת הטקסט'));
    await tester.pumpAndSettle();
    expect(did, ['copy']);
    expect(find.text('תשובה'), findsNothing);
    expect(find.text('הודעה'), findsOneWidget);
  });

  testWidgets('a tap beside it puts it back', (tester) async {
    final did = await _page(tester);
    await _hold(tester);
    await tester.tapAt(const Offset(30, 780));
    await tester.pumpAndSettle();
    expect(find.text('תשובה'), findsNothing);
    expect(did, isEmpty);
  });

  testWidgets('two quick taps open the emoji alone, and send nothing by themselves', (tester) async {
    final did = await _page(tester);
    await tester.tap(find.text('הודעה'));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text('הודעה'));
    await tester.pumpAndSettle();
    expect(find.text('🔥'), findsOneWidget);
    expect(find.text('תשובה'), findsNothing);
    expect(did, isEmpty);
    await tester.tap(find.text('🔥'));
    await tester.pumpAndSettle();
    expect(did, ['emoji 🔥']);
  });

  testWidgets('the emoji that is there comes off when it is tapped again', (tester) async {
    final did = await _page(tester, picked: '🙏');
    await _hold(tester);
    await tester.tap(find.text('🙏'));
    await tester.pumpAndSettle();
    expect(did, ['emoji null']);
  });

  testWidgets('behind the plus there are more', (tester) async {
    final did = await _page(tester);
    await _hold(tester);
    await tester.tap(find.bySemanticsLabel('עוד תגובות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('🎉'));
    await tester.pumpAndSettle();
    expect(did, ['emoji 🎉']);
  });

  for (final (name, at, height) in [
    ('at the top', Alignment.topRight, 60.0),
    ('at the bottom', Alignment.bottomLeft, 60.0),
    ('taller than the screen has room for', Alignment.center, 800.0),
  ]) {
    testWidgets('$name everything stays on the screen', (tester) async {
      await _page(tester, at: at, height: height);
      await _hold(tester);
      for (final f in [find.text('👍'), find.text('🔥'), find.text('תשובה'), find.text('העתקת הטקסט')]) {
        final r = tester.getRect(f);
        expect(r.top, greaterThanOrEqualTo(0));
        expect(r.bottom, lessThanOrEqualTo(844));
        expect(r.left, greaterThanOrEqualTo(0));
        expect(r.right, lessThanOrEqualTo(390));
      }
      expect(tester.getRect(find.text('👍')).bottom, lessThan(tester.getRect(find.text('תשובה')).top));
      expect(tester.takeException(), isNull);
    });
  }
}
