import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: Center(child: child))),
  ),
);

TextStyle _style(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style!;

void main() {
  group('AppLinkText', () {
    testWidgets('reads as a link: the link colour, and a line under it only under the mouse', (tester) async {
      var taps = 0;
      await _pump(tester, AppLinkText('דנה לוי', onTap: () => taps++));
      final colors = AppTheme.light.extension<AppColors>()!;
      expect(_style(tester, 'דנה לוי').color, colors.textLink);
      expect(_style(tester, 'דנה לוי').decoration, TextDecoration.none);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('דנה לוי')));
      await tester.pump();
      expect(_style(tester, 'דנה לוי').decoration, TextDecoration.underline);

      await tester.tap(find.text('דנה לוי'));
      expect(taps, 1);
    });

    testWidgets('a screen reader hears a link, with the label that says where it leads', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, AppLinkText('דנה לוי', semanticLabel: 'כרטיס הלקוח של דנה לוי', onTap: () {}));
      final node = tester.getSemantics(find.bySemanticsLabel('כרטיס הלקוח של דנה לוי'));
      expect(node.flagsCollection.isLink, isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('the keyboard reaches it and Enter opens it', (tester) async {
      var taps = 0;
      await _pump(tester, AppLinkText('דנה לוי', onTap: () => taps++));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_style(tester, 'דנה לוי').decoration, TextDecoration.underline, reason: 'focus shows like hover');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 1);
    });

    testWidgets('without a target the words stay plain text', (tester) async {
      await _pump(tester, const AppLinkText('רשומה שנמחקה', onTap: null));
      final colors = AppTheme.light.extension<AppColors>()!;
      expect(_style(tester, 'רשומה שנמחקה').color, colors.textPrimary);
    });

    testWidgets('inside a table row the link wins the click, the row does not open too', (tester) async {
      var link = 0, row = 0;
      await _pump(
        tester,
        AppTable(
          columns: const [AppTableColumn('לקוח'), AppTableColumn('תור')],
          rows: [
            AppTableRow(onTap: () => row++, cells: [AppLinkText('דנה לוי', onTap: () => link++), const Text('סשן 3')]),
          ],
        ),
      );
      await tester.tap(find.text('דנה לוי'));
      await tester.pump();
      expect((link, row), (1, 0));
      await tester.tap(find.text('סשן 3'));
      await tester.pump();
      expect((link, row), (1, 1));
    });
  });

  group('AppLinkRow', () {
    testWidgets('shows what the thing is, the thing itself as a link, a second line and the arrow', (tester) async {
      var taps = 0;
      await _pump(tester, AppLinkList(rows: [AppLinkRow(icon: AppIcons.chat, label: 'שיחה בוואטסאפ', value: 'השיחה עם דנה', detail: 'הודעה אחרונה היום', onTap: () => taps++)]));
      final colors = AppTheme.light.extension<AppColors>()!;
      expect(find.text('שיחה בוואטסאפ'), findsOneWidget);
      expect(_style(tester, 'השיחה עם דנה').color, colors.textPrimary, reason: 'on a phone the arrow says that it opens');
      expect(find.text('הודעה אחרונה היום'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is AppGlyphIcon && w.glyph == AppIcons.forward), findsOneWidget);
      await tester.tap(find.text('השיחה עם דנה'));
      expect(taps, 1);
    });

    testWidgets('the last row of a list has no line under it, and a row with nothing to open has no arrow', (tester) async {
      await _pump(
        tester,
        AppLinkList(
          rows: [
            AppLinkRow(icon: AppIcons.user, value: 'כרטיס הלקוח', onTap: () {}),
            const AppLinkRow(icon: AppIcons.calendar, value: 'אין תור קרוב', onTap: null),
          ],
        ),
      );
      final rows = tester.widgetList<AppLinkRow>(find.byType(AppLinkRow)).toList();
      expect([for (final r in rows) r.showDivider], [true, false]);
      expect(find.byWidgetPredicate((w) => w is AppGlyphIcon && w.glyph == AppIcons.forward), findsOneWidget);
    });
  });
}
