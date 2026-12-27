import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _question = BubbleQuote(name: 'דנה', text: 'ויש חניה?');

Future<void> _show(WidgetTester tester, Widget child, {bool desk = false, InkLook look = InkLook.lively, CalmScope calm = CalmScope.nothing}) async {
  tester.view.physicalSize = desk ? const Size(1200, 800) : const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (_, app) => DisplayScope(
        look: DisplayLook(components: look, calm: calm),
        child: app!,
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: DeskScope(
          desk: desk ? Desk.card : Desk.none,
          child: Scaffold(
            body: InkStage(
              child: Column(
                children: [
                  Expanded(child: Center(child: child)),
                  const InkFloor(child: SizedBox(height: 60, width: double.infinity)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _pull(WidgetTester tester, Finder f, double dx) async {
  final finger = await tester.startGesture(tester.getCenter(f));
  for (var i = 0; i < 12; i++) {
    await finger.moveBy(Offset(dx / 12, 0));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await finger.up();
  await tester.pumpAndSettle();
}

void main() {
  for (final (look, calm) in [(InkLook.lively, CalmScope.nothing), (InkLook.none, CalmScope.nothing), (InkLook.lively, CalmScope.components)]) {
    testWidgets('pulled to the left it is answered, once (${look.name}, ${calm.name})', (tester) async {
      var answers = 0;
      await _show(
        tester,
        look: look,
        calm: calm,
        MessageTouch(
          sender: MessageSender.client,
          words: true,
          onAnswer: () => answers++,
          child: const MessageBubble(text: 'שלום', sender: MessageSender.client, time: '10:00'),
        ),
      );
      final at = tester.getCenter(find.text('שלום'));
      await _pull(tester, find.text('שלום'), -40);
      expect(answers, 0, reason: 'too short');
      await _pull(tester, find.text('שלום'), 120);
      expect(answers, 0, reason: 'the other way');
      await _pull(tester, find.text('שלום'), -130);
      expect(answers, 1);
      expect(tester.getCenter(find.text('שלום')), at);
    });
  }

  testWidgets('one that cannot be answered does not move', (tester) async {
    await _show(
      tester,
      const MessageTouch(
        sender: MessageSender.client,
        words: true,
        child: MessageBubble(text: 'שלום', sender: MessageSender.client, time: '10:00'),
      ),
    );
    final at = tester.getCenter(find.text('שלום'));
    final finger = await tester.startGesture(at);
    await finger.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(tester.getCenter(find.text('שלום')), at);
    await finger.up();
  });

  testWidgets('what it answers stands over its words, and a tap on it goes there', (tester) async {
    var went = 0;
    await _show(
      tester,
      MessageTouch(
        sender: MessageSender.staff,
        words: true,
        quote: BubbleQuote(name: 'דנה', text: 'ויש חניה?', onTap: () => went++),
        child: const MessageBubble(text: 'כן, ממש מול', sender: MessageSender.staff, time: '10:00'),
      ),
    );
    expect(tester.getCenter(find.text('ויש חניה?')).dy, lessThan(tester.getCenter(find.text('כן, ממש מול')).dy));
    await tester.tap(find.text('ויש חניה?'));
    await tester.pumpAndSettle();
    expect(went, 1);
  });

  testWidgets('over a picture or a recording it stands outside of the bubble', (tester) async {
    await _show(
      tester,
      const MessageTouch(
        sender: MessageSender.client,
        quote: _question,
        child: MediaFileBubble(name: 'סקיצה.pdf', mime: 'application/pdf', bytes: 1000, sender: MessageSender.client, time: '10:00'),
      ),
    );
    expect(tester.getBottomLeft(find.byType(QuoteBlock)).dy, lessThanOrEqualTo(tester.getTopLeft(find.byType(MediaFileBubble)).dy));
  });

  testWidgets('the emoji say whose they are, and are counted when they are the same', (tester) async {
    final handle = tester.ensureSemantics();
    Widget touched(String? customer, String? studio) => MessageTouch(
      sender: MessageSender.client,
      words: true,
      customerReaction: customer,
      studioReaction: studio,
      child: const MessageBubble(text: 'שלום', sender: MessageSender.client, time: '10:00'),
    );
    await _show(tester, touched(null, null));
    expect(find.byType(ReactionPill), findsNothing);
    await _show(tester, touched('🙏', '🔥'));
    await tester.pumpAndSettle();
    expect(find.text('🙏 🔥'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('תגובת הלקוח: 🙏, התגובה שלכם: 🔥')), findsOneWidget);
    await _show(tester, touched('🔥', '🔥'));
    await tester.pumpAndSettle();
    expect(find.text('🔥'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('on a computer the buttons show under the mouse, and nothing moves when they do', (tester) async {
    var answers = 0;
    final picked = <String?>[];
    await _show(
      tester,
      desk: true,
      MessageTouch(
        sender: MessageSender.client,
        words: true,
        onAnswer: () => answers++,
        entries: () => [AppMenuEntry(label: 'העתקת הטקסט', icon: AppIcons.copy, onSelected: () {})],
        reactions: () => LiftReactions(onPick: picked.add),
        child: const MessageBubble(text: 'שלום', sender: MessageSender.client, time: '10:00'),
      ),
    );
    final at = tester.getRect(find.text('שלום'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(at.center);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('שלום')), at);
    await tester.tap(find.byWidgetPredicate((w) => w is AppGlyphIcon && w.glyph == AppIcons.reply));
    await tester.pumpAndSettle();
    expect(answers, 1);
    await tester.tap(find.byWidgetPredicate((w) => w is AppGlyphIcon && w.glyph == AppIcons.smile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('👍'));
    await tester.pumpAndSettle();
    expect(picked, ['👍']);
  });
}
