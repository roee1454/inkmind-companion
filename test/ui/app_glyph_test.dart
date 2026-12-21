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
}
