import 'dart:io';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';

void main() {
  test('every glyph has its SVG file in assets/icons', () {
    for (final g in AppGlyph.all) {
      expect(File(g.asset).existsSync(), isTrue, reason: g.asset);
    }
  });

  testWidgets('every glyph draws in light and dark', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Wrap(
              children: [
                for (final g in AppGlyph.all)
                  AppGlyphIcon(g, size: 20, color: const Color(0xFF123456)),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SvgPicture), findsNWidgets(AppGlyph.all.length));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a glyph keeps its size inside a bigger box, the way Icon does', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox.square(dimension: 40, child: AppGlyphIcon(AppGlyph.chat, size: 20)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(SvgPicture)), const Size(20, 20));
    expect(tester.getCenter(find.byType(SvgPicture)), tester.getCenter(find.byType(AppGlyphIcon)));
  });
}
