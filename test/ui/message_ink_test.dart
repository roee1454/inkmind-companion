import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {InkLook look = InkLook.lively, bool calm = false}) => MaterialApp(
  theme: AppTheme.light,
  home: MediaQuery(
    data: MediaQueryData(size: const Size(400, 800), disableAnimations: calm),
    child: DisplayScope(
      look: DisplayLook(components: look),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: Align(alignment: Alignment.topCenter, child: child)),
      ),
    ),
  ),
);

Widget _sent(DeliveryStatus status) => MessageBubble(text: 'קבענו, מחכה לך', sender: MessageSender.staff, time: '10:00', status: status);

/// Springs move by a frame at a time, however long a pump is.
Future<void> _run(WidgetTester tester, int ms) async {
  for (var i = 0; i < ms / 16; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  final looks = [for (final look in InkLook.values) (look, false), (InkLook.lively, true)];

  for (final (look, calm) in looks) {
    final name = calm ? 'less motion' : look.name;

    testWidgets('$name: a message is still again after each thing that happens to it', (tester) async {
      Future<void> now(DeliveryStatus status) => tester.pumpWidget(_app(InkStage(child: _sent(status)), look: look, calm: calm));
      await now(DeliveryStatus.sending);
      await _run(tester, 600);
      for (final status in [DeliveryStatus.sent, DeliveryStatus.delivered, DeliveryStatus.read, DeliveryStatus.failed, DeliveryStatus.sending, DeliveryStatus.sent]) {
        await now(status);
        await _run(tester, 3000);
        if (status != DeliveryStatus.sending) expect(tester.hasRunningAnimations, isFalse, reason: status.name);
        expect(find.bySemanticsLabel(MessageMark.labelOf(status)), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('$name: a message that arrives takes its place and rests; one that was there does not move', (tester) async {
      Widget page(bool second) => _app(
        ListView(
          children: [
            const MessageRoom(child: MessageBubble(text: 'היי', sender: MessageSender.client, time: '10:00')),
            if (second) const MessageRoom(arrival: MessageArrival(), child: MessageBubble(text: 'עוד שאלה', sender: MessageSender.client, time: '10:01')),
          ],
        ),
        look: look,
        calm: calm,
      );
      await tester.pumpWidget(page(false));
      expect(tester.hasRunningAnimations, isFalse, reason: 'opening a conversation moves nothing');
      await tester.pumpWidget(page(true));
      final room = find.byType(MessageRoom).last;
      if (!calm) {
        expect(tester.getSize(room).height, 0);
        expect(tester.hasRunningAnimations, isTrue);
      }
      await _run(tester, 2500);
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.getSize(room).height, tester.getSize(find.byType(MessageBubble).last).height);
    });
  }

  testWidgets("the bot's message takes over the room of its typing", (tester) async {
    late Size typed;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            typed = TypingIndicator.sizeOf(context, MessageSender.bot);
            return ListView(
              children: [
                MessageRoom(
                  arrival: MessageArrival(from: typed, room: typed.height),
                  child: const MessageBubble(text: 'יש מקום ביום רביעי', sender: MessageSender.bot, time: '10:00', status: DeliveryStatus.sent),
                ),
              ],
            );
          },
        ),
      ),
    );
    expect(tester.getSize(find.byType(MessageRoom)).height, typed.height);
    await _run(tester, 2500);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the size it is told is the size of the typing bubble', (tester) async {
    for (final sender in [MessageSender.bot, MessageSender.client]) {
      late Size told;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              told = TypingIndicator.sizeOf(context, sender);
              return TypingIndicator(sender: sender);
            },
          ),
        ),
      );
      expect(tester.getSize(find.byType(BubbleFill)), told, reason: sender.name);
    }
  });

  testWidgets('a room that is left gives its height back and says so', (tester) async {
    var left = false;
    Widget page(bool leaves) => _app(
      ListView(
        children: [MessageRoom(leaves: leaves, onLeft: () => left = true, child: const TypingIndicator())],
      ),
    );
    await tester.pumpWidget(page(false));
    await tester.pumpWidget(page(true));
    await _run(tester, 1200);
    expect(left, isTrue);
    expect(tester.getSize(find.byType(MessageRoom, skipOffstage: false)).height, 0);
  });

  testWidgets('a picture on its way says how far it got, and is bare once it is there', (tester) async {
    Widget page(double? progress) => _app(SizedBox.square(dimension: 200, child: PictureInk(progress: progress, builder: (_, _) => const ColoredBox(color: Colors.brown))));
    for (final progress in [0.0, 0.5]) {
      await tester.pumpWidget(page(progress));
      await _run(tester, 600);
      expect(tester.getSemantics(find.bySemanticsLabel('השליחה בדרך')).value, '${(progress * 100).round()}%');
    }
    await tester.pumpWidget(page(null));
    await _run(tester, 2500);
    expect(find.bySemanticsLabel('השליחה בדרך'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
