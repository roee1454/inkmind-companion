import 'package:companion/features/shell/widgets/modal_scrim.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a dialog dims the area beside the navigator too, and a click there closes it', (tester) async {
    final scrim = ModalScrim.instance..reset();
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          textDirection: TextDirection.ltr,
          children: [
            const SizedBox(width: 200, child: ModalScrimLayer(key: Key('side'))),
            Expanded(
              child: Navigator(
                key: navKey,
                observers: [scrim.observer()],
                onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('page'))),
              ),
            ),
          ],
        ),
      ),
    );
    ColoredBox? side() {
      final f = find.descendant(of: find.byKey(const Key('side')), matching: find.byType(ColoredBox));
      return f.evaluate().isEmpty ? null : tester.widget<ColoredBox>(f.first);
    }

    expect(side(), isNull);
    showDialog<void>(context: navKey.currentContext!, useRootNavigator: false, barrierColor: const Color(0x80000000), builder: (_) => const Dialog(child: Text('dialog')));
    await tester.pumpAndSettle();
    expect(find.text('dialog'), findsOneWidget);
    expect(side()!.color, const Color(0x80000000));

    await tester.tapAt(const Offset(100, 300));
    await tester.pumpAndSettle();
    expect(find.text('dialog'), findsNothing);
    expect(side(), isNull);
    expect(scrim.routes, isEmpty);
  });

  testWidgets('a dialog over a dialog dims the area beside the navigator once more, as it does the page', (tester) async {
    final scrim = ModalScrim.instance..reset();
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          textDirection: TextDirection.ltr,
          children: [
            const SizedBox(width: 200, child: ModalScrimLayer(key: Key('side'))),
            Expanded(
              child: Navigator(
                key: navKey,
                observers: [scrim.observer()],
                onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('page'))),
              ),
            ),
          ],
        ),
      ),
    );
    final dims = find.descendant(of: find.byKey(const Key('side')), matching: find.byType(ColoredBox));
    for (final text in ['first', 'second']) {
      showDialog<void>(context: navKey.currentContext!, useRootNavigator: false, barrierColor: const Color(0x80000000), builder: (_) => Dialog(child: Text(text)));
      await tester.pumpAndSettle();
    }
    expect(dims, findsNWidgets(2));

    // A click there closes the upper one only.
    await tester.tapAt(const Offset(100, 300));
    await tester.pumpAndSettle();
    expect(find.text('second'), findsNothing);
    expect(find.text('first'), findsOneWidget);
    expect(dims, findsOneWidget);
    scrim.reset();
  });

  testWidgets('a menu or a sheet without a barrier colour leaves the navigation alone', (tester) async {
    final scrim = ModalScrim.instance..reset();
    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Navigator(
          key: navKey,
          observers: [scrim.observer()],
          onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('page'))),
        ),
      ),
    );
    showDialog<void>(context: navKey.currentContext!, useRootNavigator: false, barrierColor: const Color(0x00000000), builder: (_) => const Text('clear'));
    await tester.pumpAndSettle();
    expect(scrim.routes, isEmpty);
  });
}
