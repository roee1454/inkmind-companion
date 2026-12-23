import 'package:go_router/src/match.dart' show ImperativeRouteMatch;
import 'package:go_router/go_router.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The text input inside an [AppTextField] found by its label.
Finder inputLabelled(String label) {
  return find.descendant(of: find.widgetWithText(AppTextField, label), matching: find.byType(EditableText));
}

/// While a page transition runs the old page is still in the tree; the newest input is the last one.
Future<void> type(WidgetTester tester, String label, String value) => tester.enterText(inputLabelled(label).last, value);

Finder button(String label) => find.widgetWithText(AppButton, label);

/// The "Sign in with Google" button, which follows Google's look instead of [AppButton].
Finder googleButton(String label) => find.widgetWithText(GoogleSignInButton, label);

/// The search of a top bar is behind its icon; this opens it.
Future<void> openTopBarSearch(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('חיפוש'));
  await tester.pumpAndSettle();
}

/// A tab of a top bar; it is scrolled into view first, because on a narrow screen the tabs scroll.
Future<void> tapTopTab(WidgetTester tester, String label) async {
  final tab = find.descendant(of: find.byType(AppTopBar), matching: find.text(label));
  await tester.ensureVisible(tab);
  await tester.pumpAndSettle();
  await tester.tap(tab);
}

/// The page on top, including one opened with `push`, which the router's route information (the web address) lags behind.
Uri topLocation(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  final top = config.last;
  return top is ImperativeRouteMatch ? top.matches.uri : config.uri;
}

extension GlyphFinders on CommonFinders {
  /// Finds a drawn [AppGlyphIcon] by the glyph it shows (the replacement of `find.byIcon`).
  Finder byGlyph(AppGlyph glyph) => find.byWidgetPredicate((w) => w is AppGlyphIcon && w.glyph == glyph, description: 'AppGlyphIcon(${glyph.name})');
}

/// What a page of a [PagedList] promises on a computer: it has a pager, nothing scrolls and the pager stays inside the
/// list's box.
void expectPageFits(WidgetTester tester) {
  final list = find.byType(PagedList);
  expect(list, findsOneWidget);
  final pager = find.descendant(of: list, matching: find.byType(AppPager));
  expect(pagerShown(tester), isTrue, reason: 'more than one page');
  final scroll = tester.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first);
  expect(scroll.position.maxScrollExtent, 0, reason: 'a page fits its window, so it never scrolls');
  expect(tester.getRect(pager).bottom, lessThanOrEqualTo(tester.getRect(list).bottom));
}

/// The pager of the list on screen.
AppPager pagerOf(WidgetTester tester) => tester.widget<AppPager>(find.byType(AppPager));

/// A list that fits its window keeps its pager out of sight (it is built, and not drawn): its arrows tell.
bool pagerShown(WidgetTester tester) =>
    find.descendant(of: find.byType(AppPager), matching: find.byType(AppIconButton)).hitTestable().evaluate().isNotEmpty;

/// Turns to the next page of the list on screen.
Future<void> nextPage(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('העמוד הבא'));
  await tester.pump();
  await tester.pump();
}
