import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';

/// Which way a chevron is drawn on screen. The chevron glyphs mirror themselves with the text direction, so the answer
/// depends on the glyph and on whether the [Icon] wrapped it in a mirroring transform.
String drawnPointing(WidgetTester tester, Finder icon) {
  final data = tester.widget<Icon>(icon).icon!;
  final glyphPointsLeft = data == AppIcons.back;
  final mirror = find.descendant(of: icon, matching: find.byType(Transform));
  final mirrored = mirror.evaluate().isNotEmpty && tester.widget<Transform>(mirror.first).transform.storage[0] < 0;
  return glyphPointsLeft != mirrored ? 'left' : 'right';
}

Widget hebrew(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('in Hebrew a row that opens something ends with a chevron pointing left', (tester) async {
    await tester.pumpWidget(hebrew(AppListRow(title: 'שינוי סטטוס', showChevron: true, onTap: () {})));
    expect(drawnPointing(tester, find.byIcon(AppIcons.forward)), 'left');
  });

  testWidgets('in Hebrew the back button points right', (tester) async {
    await tester.pumpWidget(
      hebrew(AppTopBar(title: 'פרויקט', tabs: const [AppTabData('הכל')], index: 0, onChanged: (_) {}, onBack: () {})),
    );
    expect(drawnPointing(tester, find.byIcon(AppIcons.back)), 'right');
  });

  testWidgets('a checklist step that opens something points left in Hebrew', (tester) async {
    await tester.pumpWidget(
      hebrew(ChecklistItem(icon: AppIcons.calendar, title: 'קביעת תור', description: 'הסשן הבא', onTap: () {})),
    );
    expect(drawnPointing(tester, find.byIcon(AppIcons.forward)), 'left');
  });

  test('chevron glyphs are picked only in AppIcons, never by the layout direction', () {
    // The glyphs already mirror themselves; choosing one by Directionality flips them a second time (the old
    // AppIcons.forward(context) did, and every row and step in the calendar and projects pointed the wrong way).
    final offenders = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      if (f.path.endsWith('app_icons.dart')) continue;
      final src = f.readAsStringSync();
      if (RegExp(
        r'Icons\.(chevron_(left|right)|arrow_(back|forward)|keyboard_arrow_(left|right)|navigate_(before|next))',
      ).hasMatch(src)) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty, reason: 'use AppIcons.back or AppIcons.forward');
    expect(AppIcons.back.matchTextDirection && AppIcons.forward.matchTextDirection, isTrue);
  });
}
