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

  test('the splash is light blue under dark ink, deep blue under light ink, and a tint under a signal colour', () {
    expect(AppGlyphIcon.splashFor(Palette.navy900), Palette.azure300);
    expect(AppGlyphIcon.splashFor(Palette.slate600), Palette.azure300);
    expect(AppGlyphIcon.splashFor(Palette.white), Palette.azure600);
    expect(AppGlyphIcon.splashFor(Palette.navy100), Palette.azure600);
    final danger = AppGlyphIcon.splashFor(Palette.red600);
    expect(danger.a, closeTo(0.3, 0.001));
    expect(danger.withValues(alpha: 1), Palette.red600);
    // A faded icon fades its splash with it.
    expect(AppGlyphIcon.splashFor(Palette.navy900.withValues(alpha: 0.5)).a, closeTo(0.5, 0.001));
  });

  test('a glyph file holds only the ink and, at most, one splash', () {
    for (final g in AppGlyph.all) {
      final svg = File(g.asset).readAsStringSync();
      expect('<path'.allMatches(svg).length, inInclusiveRange(1, 2), reason: g.asset);
      expect(svg.contains('fill="currentColor"'), isTrue, reason: g.asset);
      expect('#FF00FF'.allMatches(svg).length, lessThanOrEqualTo(1), reason: g.asset);
    }
  });
}
