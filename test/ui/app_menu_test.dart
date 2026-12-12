import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _screen = Size(402, 874);

/// Opens an [AppMenuButton] whose trigger sits at [alignment] of a phone-sized right-to-left screen; returns the trigger's
/// and the menu's rectangles.
Future<({Rect anchor, Rect menu})> _open(
  WidgetTester tester,
  Alignment alignment,
) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('he'),
      supportedLocales: const [Locale('he')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(
        body: Align(
          alignment: alignment,
          child: AppMenuButton(
            entries: [
              AppMenuEntry(
                label: 'תור חדש',
                icon: AppIcons.calendar,
                onSelected: () {},
              ),
              AppMenuEntry(
                label: 'חסימת זמן',
                icon: AppIcons.clock,
                onSelected: () {},
              ),
            ],
            builder: (context, toggle) => AppIconButton(
              icon: AppIcons.plus,
              onPressed: toggle,
              semanticLabel: 'הוספה',
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  final anchor = tester.getRect(find.bySemanticsLabel('הוספה'));
  await tester.tap(find.bySemanticsLabel('הוספה'));
  await tester.pump(const Duration(milliseconds: 400));
  // The menu's own surface: the nearest ancestor of an entry that is a Material (what draws the menu's panel).
  final panels = find
      .ancestor(
        of: find.byType(AppMenuItem).first,
        matching: find.byType(Material),
      )
      .evaluate();
  final rects =
      [for (final e in panels) tester.getRect(find.byWidget(e.widget))]
          .where((r) => r.width < _screen.width)
          .toList()
        ..sort((a, b) => b.width.compareTo(a.width));
  return (anchor: anchor, menu: rects.first);
}

void main() {
  for (final a in {
    'top left': Alignment.topLeft,
    'top right': Alignment.topRight,
    'center': Alignment.center,
  }.entries) {
    testWidgets('menu opens under its trigger, on screen (${a.key})', (
      tester,
    ) async {
      final r = await _open(tester, a.value);
      expect(r.menu.top, greaterThanOrEqualTo(r.anchor.bottom));
      expect(r.menu.top - r.anchor.bottom, lessThanOrEqualTo(Space.sm));
      expect(r.menu.left, greaterThanOrEqualTo(0));
      expect(r.menu.right, lessThanOrEqualTo(_screen.width));
      // Flush with the trigger on one side, so it reads as coming out of it.
      // A trigger in the middle of a narrow screen has no side the menu fits on while flush with it; it only has to stay on screen.
      if (a.key == 'center') return;
      final flush =
          (r.menu.left - r.anchor.left).abs() < 1 ||
          (r.menu.right - r.anchor.right).abs() < 1;
      // (A trigger at the very edge of the screen is kept a little inside by the menu.)
      expect(flush, isTrue, reason: 'anchor ${r.anchor} menu ${r.menu}');
    });
  }
}
