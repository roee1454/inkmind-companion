import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import '../support/finders.dart';

/// Which way a chevron is drawn on screen. The chevron glyphs mirror themselves with the text direction, so the answer
/// depends on the glyph and on whether [AppGlyphIcon] flips it for right-to-left text.
String drawnPointing(WidgetTester tester, Finder icon) {
  final glyph = tester.widget<AppGlyphIcon>(icon).glyph;
  final glyphPointsLeft = glyph == AppIcons.back;
  final mirrored = glyph.mirrorsInRtl && Directionality.of(tester.element(icon)) == TextDirection.rtl;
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
    expect(drawnPointing(tester, find.byGlyph(AppIcons.forward)), 'left');
  });

  testWidgets('in Hebrew the back button points right', (tester) async {
    await tester.pumpWidget(
      hebrew(AppTopBar(title: 'פרויקט', tabs: const [AppTabData('הכל')], index: 0, onChanged: (_) {}, onBack: () {})),
    );
    expect(drawnPointing(tester, find.byGlyph(AppIcons.back)), 'right');
  });

  testWidgets('a setup strip that opens something points left in Hebrew', (tester) async {
    await tester.pumpWidget(
      hebrew(SetupStrip(title: 'הבוט עוד לא קובע תורים', detail: 'חסר בהגדרות: יומן גוגל', onTap: () {})),
    );
    expect(drawnPointing(tester, find.byGlyph(AppIcons.forward)), 'left');
  });

  testWidgets('the plain chevrons point the same way as the ones in ink', (tester) async {
    for (final glyph in [AppIcons.back, AppIcons.forward]) {
      expect(glyph.regular.matchTextDirection, isTrue, reason: '$glyph mirrors itself in Hebrew');
    }
  });

  test('chevron glyphs are picked only in AppIcons, never by the layout direction', () {
    // The glyphs already mirror themselves; choosing one by Directionality flips them a second time (the old
    // AppIcons.forward(context) did, and every row and step in the calendar and projects pointed the wrong way).
    final offenders = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      // The two files that say what each glyph is.
      if (f.path.endsWith('app_icons.dart') || f.path.endsWith('app_glyph.dart')) continue;
      final src = f.readAsStringSync();
      if (RegExp(
        r'Icons\.(chevron_(left|right)|arrow_(back|forward)|keyboard_arrow_(left|right)|navigate_(before|next))',
      ).hasMatch(src)) {
        offenders.add(f.path);
      }
    }
    expect(offenders, isEmpty, reason: 'use AppIcons.back or AppIcons.forward');
    expect(AppIcons.back.mirrorsInRtl && AppIcons.forward.mirrorsInRtl, isTrue);
  });
}
