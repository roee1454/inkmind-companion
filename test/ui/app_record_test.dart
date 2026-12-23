import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pump(WidgetTester tester, Widget child, {Size size = const Size(1200, 900)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: child)),
    ),
  );
}

void main() {
  group('RecordColumns', () {
    const page = RecordColumns(header: Text('ראש'), top: [Text('למעלה')], main: [Text('טבלה')], side: [Text('קישורים')], rest: [Text('המשך')]);

    testWidgets('with room, the side stands in a rail at the end, beside the tables', (tester) async {
      await _pump(tester, page);
      expect(tester.getTopLeft(find.text('קישורים')).dy, tester.getTopLeft(find.text('טבלה')).dy);
      expect(tester.getCenter(find.text('קישורים')).dx, lessThan(tester.getCenter(find.text('טבלה')).dx), reason: 'right to left: the end is the left');
      expect(tester.getTopLeft(find.text('למעלה')).dy, lessThan(tester.getTopLeft(find.text('טבלה')).dy));
    });

    testWidgets('on a laptop it is one column, the links before the rest of the tables', (tester) async {
      await _pump(tester, page, size: const Size(760, 900));
      final ys = [for (final t in ['ראש', 'למעלה', 'טבלה', 'קישורים', 'המשך']) tester.getTopLeft(find.text(t)).dy];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(ys.toSet(), hasLength(5));
    });
  });

  testWidgets('the stages run across, and a screen reader hears each with its state', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const StageTrack(
        steps: [
          TimelineStepData(label: 'פנייה', date: 'בוצע', state: TimelineState.done),
          TimelineStepData(label: 'בעבודה', date: 'מאז 18.12', state: TimelineState.current),
          TimelineStepData(label: 'הושלם', date: 'בהמשך', state: TimelineState.upcoming),
        ],
      ),
    );
    expect(tester.getCenter(find.text('פנייה')).dx, greaterThan(tester.getCenter(find.text('הושלם')).dx));
    expect(tester.getTopLeft(find.text('פנייה')).dy, tester.getTopLeft(find.text('הושלם')).dy);
    expect(find.text('מאז 18.12'), findsOneWidget);
    expect(find.text('בהמשך'), findsNothing, reason: 'only the current stage carries a date');
    expect(find.bySemanticsLabel('פנייה, בוצע'), findsOneWidget);
    expect(find.bySemanticsLabel('הושלם, בהמשך'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a table row with a menu opens it from its end, and the footer stays under the rows', (tester) async {
    var opened = 0, picked = 0, more = 0;
    await _pump(
      tester,
      AppTable(
        arrows: true,
        columns: const [AppTableColumn('תור')],
        rows: [
          AppTableRow(onTap: () => opened++, menu: [AppMenuEntry(label: 'הצגה ביומן', icon: AppIcons.calendar, onSelected: () => picked++)], cells: const [Text('סשן 3')]),
          AppTableRow(onTap: () => opened++, cells: const [Text('סשן 2')]),
        ],
        footer: AppLinkText('עוד 4 תורים', onTap: () => more++),
      ),
    );
    expect(find.bySemanticsLabel('אפשרויות נוספות'), findsOneWidget, reason: 'only the row that has a menu');
    await tester.tap(find.bySemanticsLabel('אפשרויות נוספות'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('הצגה ביומן'));
    await tester.pumpAndSettle();
    expect((opened, picked), (0, 1), reason: 'the menu does not open the row');
    await tester.tap(find.text('סשן 2'));
    await tester.tap(find.text('עוד 4 תורים'));
    expect((opened, more), (1, 1));
  });

  testWidgets('a badge in a narrow cell is cut short instead of spilling over', (tester) async {
    await _pump(tester, const Center(child: SizedBox(width: 90, child: StatusBadge(label: 'ממתין לסגירה עוד מאתמול', tone: StatusTone.warning))));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(StatusBadge)).width, lessThanOrEqualTo(90));
  });
}
