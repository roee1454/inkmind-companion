import 'package:companion/app/app_router.dart';
import 'package:companion/core/routing/route_guard.dart';
import 'support/test_app.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpApp(WidgetTester tester, {Size size = const Size(900, 1600)}) async {
  final app = TestApp();
  await app.pump(tester, size: size);
  app.container.read(routerProvider).go(Paths.playground);
  // The page transition runs 300 ms; until it ends the splash is still in the tree.
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Spinners turn forever, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// Opens a playground page through the bottom navigation.
Future<void> _goTo(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(AppBottomNav), matching: find.text(label)));
  await tester.pump();
}

/// Scrolls the page by dragging in the list's 16px padding (the list is 520
/// wide, centered in 900). Dragging in the middle would land on a wheel picker
/// once one is on screen.
Future<void> _show(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 120 && finder.hitTestable().evaluate().isEmpty; i++) {
    await tester.dragFrom(const Offset(198, 800), const Offset(0, -400));
    await tester.pump();
  }
  expect(finder.hitTestable(), findsWidgets);
}

void main() {
  testWidgets('every page of the playground is reachable and lists its sections', (tester) async {
    await _pumpApp(tester);
    expect(Directionality.of(tester.element(find.byType(Scaffold))), TextDirection.rtl);

    const pages = {
      'יסודות': ['יסודות', 'כפתורים'],
      'קלט': ['שדות קלט', 'בחירה וניווט', 'בוחרים'],
      'תצוגה': ['הצגת מידע', 'כרטיסים ותהליכים', 'דברים שמחכים להחלטה'],
      'משוב': ['משוב והתקדמות', 'תפריטים', 'חלונות ובוחרים'],
      'שיחה וניווט': ['שיחה ושורת כתיבה', 'מחוות על שורות והודעות', 'ניווט למחשב'],
    };
    for (final entry in pages.entries) {
      await _goTo(tester, entry.key);
      for (final title in entry.value) {
        await _show(tester, find.text(title));
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme toggle switches to dark and back', (tester) async {
    await _pumpApp(tester);
    Brightness brightness() => Theme.of(tester.element(find.byType(Scaffold))).brightness;

    final start = brightness();
    await tester.tap(find.bySemanticsLabel(start == Brightness.light ? 'מצב כהה' : 'מצב בהיר'));
    await _settle(tester);
    expect(brightness(), isNot(start));
  });

  testWidgets('wide windows get the side navigation instead of the bottom bar', (tester) async {
    await _pumpApp(tester, size: const Size(1300, 900));
    expect(find.byType(SideNavigation), findsOneWidget);
    expect(find.byType(AppBottomNav), findsNothing);

    await tester.tap(find.descendant(of: find.byType(SideNavigation), matching: find.text('קלט')));
    await tester.pump();
    expect(find.text('מגרש משחקים · קלט'), findsOneWidget);
  });

  testWidgets('a page keeps its state when you switch away and back', (tester) async {
    await _pumpApp(tester);
    await _goTo(tester, 'קלט');
    await tester.enterText(find.byType(TextField).first, 'דנה');
    await tester.pump();

    await _goTo(tester, 'יסודות');
    await _goTo(tester, 'קלט');
    expect(find.text('דנה'), findsOneWidget);
  });

  testWidgets('switch and checkbox toggle on tap', (tester) async {
    await _pumpApp(tester);
    await _goTo(tester, 'קלט');
    await _show(tester, find.text('בוט פעיל בשיחה'));

    final finder = find.byWidgetPredicate((w) => w is AppSwitch && w.semanticLabel == 'בוט פעיל בשיחה');
    expect(tester.widget<AppSwitch>(finder).value, isFalse);
    await tester.tap(finder);
    await tester.pump();
    expect(tester.widget<AppSwitch>(finder).value, isTrue);
  });

  testWidgets('amount field keeps digits only and feeds the live display', (tester) async {
    await _pumpApp(tester);
    await _goTo(tester, 'קלט');
    await _show(tester, find.text('סכום הפיקדון'));

    final field = find.descendant(of: find.byType(AppAmountField), matching: find.byType(TextField));
    await tester.enterText(field, '12a50');
    await tester.pump();
    expect(find.text('1,250'), findsWidgets);
  });

  testWidgets('destructive dialog resolves to the tapped button', (tester) async {
    await _pumpApp(tester);
    await _goTo(tester, 'משוב');
    await _show(tester, find.text('דיאלוג אישור'));
    await tester.tap(find.text('דיאלוג אישור'));
    await _settle(tester);
    expect(find.text('ביטול תור'), findsOneWidget);

    await tester.tap(find.text('ביטול התור'));
    await _settle(tester);
    await _show(tester, find.textContaining('תוצאה אחרונה'));
    expect(find.text('תוצאה אחרונה: אושר'), findsOneWidget);
  });

  testWidgets('select field opens the options sheet and keeps the choice', (tester) async {
    await _pumpApp(tester);
    await _goTo(tester, 'קלט');
    await _show(tester, find.text('סוג הקעקוע'));
    await tester.tap(find.text('בחרו אפשרות'));
    await _settle(tester);
    await tester.tap(find.text('קעקוע גדול'));
    await _settle(tester);
    expect(find.text('גדול'), findsOneWidget);
  });
}
