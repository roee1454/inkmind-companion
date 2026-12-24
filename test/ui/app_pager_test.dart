import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The pager of a list on a computer, and the list that cuts itself into pages that fit the window's height.
void main() {
  Future<void> pump(WidgetTester tester, Widget child, {Size size = const Size(600, 400)}) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: child)),
      ),
    );
    // The layout answers after its frame (how many rows fit), and the page numbers follow it.
    await tester.pump();
    await tester.pump();
  }

  Widget row(int i, {double height = 50}) => SizedBox(height: height, child: Text('שורה $i'));

  /// The rows on screen: laid out, painted and touchable.
  List<int> shown(WidgetTester tester, {int of = 60}) => [
    for (var i = 0; i < of; i++)
      if (find.text('שורה $i').hitTestable().evaluate().isNotEmpty) i,
  ];

  bool hasPager(WidgetTester tester) => find.byType(AppPager).hitTestable().evaluate().isNotEmpty;

  Finder number(int n) => find.descendant(of: find.byType(AppPager), matching: find.text('$n'));

  group('pagerSlots', () {
    test('shows every page while they fit', () {
      expect(pagerSlots(page: 0, pages: 1), [0]);
      expect(pagerSlots(page: 3, pages: 7), [0, 1, 2, 3, 4, 5, 6]);
      expect(pagerSlots(page: 2, pages: 5, max: 5), [0, 1, 2, 3, 4]);
    });

    test('keeps the first, the last and the pages around the open one', () {
      expect(pagerSlots(page: 0, pages: 12), [0, 1, 2, 3, 4, null, 11]);
      expect(pagerSlots(page: 3, pages: 12), [0, 1, 2, 3, 4, null, 11]);
      expect(pagerSlots(page: 4, pages: 12), [0, null, 3, 4, 5, null, 11]);
      expect(pagerSlots(page: 7, pages: 12), [0, null, 6, 7, 8, null, 11]);
      expect(pagerSlots(page: 8, pages: 12), [0, null, 7, 8, 9, 10, 11]);
      expect(pagerSlots(page: 11, pages: 12), [0, null, 7, 8, 9, 10, 11]);
    });

    test('in five places', () {
      expect(pagerSlots(page: 1, pages: 9, max: 5), [0, 1, 2, null, 8]);
      expect(pagerSlots(page: 4, pages: 9, max: 5), [0, null, 4, null, 8]);
      expect(pagerSlots(page: 7, pages: 9, max: 5), [0, null, 6, 7, 8]);
    });

    test('the neighbours of the open page are always there, or it is the first or the last', () {
      for (final max in [5, 7]) {
        for (var pages = 1; pages < 30; pages++) {
          for (var page = 0; page < pages; page++) {
            final slots = pagerSlots(page: page, pages: pages, max: max);
            expect(slots.length, lessThanOrEqualTo(max));
            expect(slots, contains(page));
            expect(slots.first, 0);
            expect(slots.last, pages - 1);
            if (max == 7) {
              if (page > 0) expect(slots, contains(page - 1));
              if (page < pages - 1) expect(slots, contains(page + 1));
            }
          }
        }
      }
    });
  });

  group('AppPager', () {
    testWidgets('a number opens its page, the arrows the one before and after', (tester) async {
      final asked = <int>[];
      await pump(tester, Center(child: AppPager(page: 2, pages: 12, onPage: asked.add)));
      expect(number(1), findsOneWidget);
      expect(number(5), findsOneWidget);
      expect(number(6), findsNothing);
      expect(number(12), findsOneWidget);
      expect(find.text('…'), findsOneWidget);

      await tester.tap(number(5));
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.tap(find.bySemanticsLabel('העמוד הקודם'));
      // The open page is not a button.
      await tester.tap(number(3));
      expect(asked, [4, 3, 1]);
    });

    testWidgets('no way back from the first page, none forward from the last', (tester) async {
      final asked = <int>[];
      await pump(tester, Center(child: AppPager(page: 0, pages: 3, onPage: asked.add)));
      await tester.tap(find.bySemanticsLabel('העמוד הקודם'));
      expect(asked, isEmpty);

      await pump(tester, Center(child: AppPager(page: 2, pages: 3, onPage: asked.add)));
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      expect(asked, isEmpty);
    });

    testWidgets('in Hebrew the first page is at the right and "back" is to its right', (tester) async {
      await pump(tester, Center(child: AppPager(page: 1, pages: 4, onPage: (_) {})));
      final back = tester.getCenter(find.bySemanticsLabel('העמוד הקודם')).dx;
      final forward = tester.getCenter(find.bySemanticsLabel('העמוד הבא')).dx;
      expect(back, greaterThan(tester.getCenter(number(1)).dx));
      expect(tester.getCenter(number(1)).dx, greaterThan(tester.getCenter(number(4)).dx));
      expect(tester.getCenter(number(4)).dx, greaterThan(forward));
    });

    testWidgets('five numbers in a pane, words in a very narrow place', (tester) async {
      await pump(tester, Center(child: SizedBox(width: 400, child: AppPager(page: 5, pages: 12, onPage: (_) {}))));
      expect(number(6), findsOneWidget);
      expect(number(5), findsNothing);
      expect(number(7), findsNothing);
      expect(tester.takeException(), isNull);

      await pump(tester, Center(child: SizedBox(width: 280, child: AppPager(page: 5, pages: 12, onPage: (_) {}))));
      expect(find.text('עמוד 6 מתוך 12'), findsOneWidget);
      expect(number(6), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('three dots follow the last number of a list that goes on', (tester) async {
      await pump(tester, Center(child: AppPager(page: 0, pages: 3, more: true, onPage: (_) {})));
      expect(find.text('…'), findsOneWidget);
    });
  });

  group('PagedList', () {
    testWidgets('a list that fits has no pager, also when it fits only without the pager', (tester) async {
      await pump(tester, PagedList(count: 8, extent: 50, itemBuilder: (_, i) => row(i)));
      expect(shown(tester), [0, 1, 2, 3, 4, 5, 6, 7]);
      expect(hasPager(tester), isFalse);
    });

    testWidgets('a longer list shows the rows that fit above the pager, and the pager turns the page', (tester) async {
      await pump(tester, PagedList(count: 30, extent: 50, itemBuilder: (_, i) => row(i)));
      // 400 high, 56 of it the pager: six rows of 50.
      expect(shown(tester), [0, 1, 2, 3, 4, 5]);
      expect(hasPager(tester), isTrue);
      expect(number(5), findsOneWidget);
      expect(number(6), findsNothing);

      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.pump();
      await tester.pump();
      expect(shown(tester), [6, 7, 8, 9, 10, 11]);

      await tester.tap(number(5));
      await tester.pump();
      await tester.pump();
      expect(shown(tester), [24, 25, 26, 27, 28, 29]);

      await tester.tap(find.bySemanticsLabel('העמוד הקודם'));
      await tester.pump();
      await tester.pump();
      expect(shown(tester), [18, 19, 20, 21, 22, 23]);
    });

    testWidgets('rows of different heights: a page ends at the last row that fits whole, and no row is skipped', (tester) async {
      double height(int i) => const [40.0, 100.0, 64.0, 130.0][i % 4];
      await pump(tester, PagedList(count: 23, extent: 60, itemBuilder: (_, i) => row(i, height: height(i))));
      final seen = <int>[];
      for (var page = 0; page < 30; page++) {
        final rows = shown(tester);
        expect(rows, isNotEmpty);
        final pager = tester.getRect(find.byType(AppPager));
        for (final i in rows) {
          expect(tester.getRect(find.text('שורה $i')).bottom, lessThanOrEqualTo(pager.top), reason: 'row $i is cut by the pager');
        }
        // One more row would not have fitted.
        if (rows.last < 22) {
          final used = rows.fold(0.0, (sum, i) => sum + height(i));
          expect(used + height(rows.last + 1), greaterThan(400 - AppPager.height));
        }
        seen.addAll(rows);
        if (rows.last == 22) break;
        await tester.tap(find.bySemanticsLabel('העמוד הבא'));
        await tester.pump();
        await tester.pump();
      }
      expect(seen, [for (var i = 0; i < 23; i++) i]);

      // And back to the start, page by page, without losing a row either.
      final back = <int>[];
      for (var page = 0; page < 30; page++) {
        back.insertAll(0, shown(tester).where((i) => !back.contains(i)));
        if (shown(tester).first == 0) break;
        await tester.tap(find.bySemanticsLabel('העמוד הקודם'));
        await tester.pump();
        await tester.pump();
      }
      expect(back, [for (var i = 0; i < 23; i++) i]);
    });

    testWidgets('a window that changes size keeps the first row first', (tester) async {
      await pump(tester, PagedList(count: 30, extent: 50, itemBuilder: (_, i) => row(i)));
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.pump();
      await tester.pump();
      expect(shown(tester).first, 6);

      await tester.binding.setSurfaceSize(const Size(600, 620));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(shown(tester), [6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]);
    });

    testWidgets('a header stays above the rows of every page and takes its height from them', (tester) async {
      await pump(
        tester,
        PagedList(count: 30, extent: 50, header: const SizedBox(height: 60, child: Text('סינון')), itemBuilder: (_, i) => row(i)),
      );
      expect(shown(tester), [0, 1, 2, 3, 4]);
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.pump();
      await tester.pump();
      expect(shown(tester), [5, 6, 7, 8, 9]);
      expect(find.text('סינון').hitTestable(), findsOneWidget);
    });

    testWidgets('space around the rows and between them counts', (tester) async {
      await pump(
        tester,
        PagedList(count: 30, extent: 50, gap: 10, padding: const EdgeInsets.fromLTRB(16, 20, 16, 20), itemBuilder: (_, i) => row(i)),
      );
      // 400 - 56 - 40 = 304: five rows and four gaps are 290.
      expect(shown(tester), [0, 1, 2, 3, 4]);
      expect(tester.getTopLeft(find.text('שורה 1')).dy - tester.getTopLeft(find.text('שורה 0')).dy, 60);
    });

    testWidgets('another search goes back to the first page; rows that left take the last page there is', (tester) async {
      Widget list(int count, Object key) => PagedList(count: count, extent: 50, resetKey: key, itemBuilder: (_, i) => row(i));
      await pump(tester, list(30, 'a'));
      await tester.tap(number(5));
      await tester.pump();
      await tester.pump();
      expect(shown(tester).first, 24);

      await pump(tester, list(14, 'a'));
      await tester.pump();
      expect(shown(tester), [8, 9, 10, 11, 12, 13]);

      await pump(tester, list(14, 'b'));
      await tester.pump();
      expect(shown(tester), [0, 1, 2, 3, 4, 5]);
    });

    testWidgets('the footer of a list that goes on is built when a page reaches the last loaded row', (tester) async {
      var built = 0;
      Widget list(int count) => PagedList(
        count: count,
        extent: 50,
        more: Builder(
          builder: (_) {
            built++;
            return const SizedBox(height: 64, child: Text('טוען עוד'));
          },
        ),
        itemBuilder: (_, i) => row(i),
      );
      await pump(tester, list(20));
      expect(built, 0);
      expect(find.text('…'), findsOneWidget);

      await tester.tap(number(3));
      await tester.pump();
      await tester.pump();
      // Rows 12 to 17 fill the page; the next page holds the last two and the footer.
      expect(shown(tester), [12, 13, 14, 15, 16, 17]);
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.pump();
      await tester.pump();
      expect(shown(tester), [18, 19]);
      expect(find.text('טוען עוד').hitTestable(), findsOneWidget);
      expect(built, greaterThan(0));

      // The next rows arrive: they fill the page, and the footer waits after the new last row.
      await pump(tester, list(40));
      await tester.pump();
      expect(shown(tester), [18, 19, 20, 21, 22, 23]);
      expect(find.text('טוען עוד').hitTestable(), findsNothing);
    });

    testWidgets('a page kept outside opens in the next copy of the list, unless the search changed', (tester) async {
      final position = PagedListPosition();
      Widget list(String copy, String query) =>
          PagedList(key: ValueKey(copy), count: 30, extent: 50, resetKey: query, position: position, itemBuilder: (_, i) => row(i));
      await pump(tester, list('a', ''));
      final first = shown(tester);
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.pump();
      await tester.pump();
      final second = shown(tester);
      expect(second.first, first.last + 1);

      await pump(tester, list('b', ''));
      await tester.pump();
      expect(shown(tester), second);

      await pump(tester, list('b', 'דנה'));
      await tester.pump();
      expect(shown(tester), first, reason: 'a new search starts from its first page');
      await pump(tester, list('c', ''));
      await tester.pump();
      expect(shown(tester), first, reason: 'and the page of the old search is forgotten');
    });

    testWidgets('reveal turns once to the page of a row that is not shown', (tester) async {
      Widget list(Object? reveal) => PagedList(count: 20, extent: 50, keyOf: (i) => 'k$i', reveal: reveal, itemBuilder: (_, i) => row(i));
      await pump(tester, list('k12'));
      await tester.pump();
      expect(shown(tester), contains(12));
      await tester.tap(find.bySemanticsLabel('העמוד הקודם'));
      await tester.pump();
      await tester.pump();
      expect(shown(tester), isNot(contains(12)), reason: 'it does not pull the reader back');
    });

    testWidgets('a row taller than the window can be scrolled', (tester) async {
      await pump(tester, PagedList(count: 3, extent: 50, itemBuilder: (_, i) => row(i, height: 700)));
      expect(shown(tester), [0]);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(PagedList), const Offset(0, -500));
      await tester.pump();
      expect(hasPager(tester), isTrue);
    });

    testWidgets('a table page is built from a range of rows whose heights are given', (tester) async {
      final built = <(int, int)>[];
      // Rows of 50 in groups of four, a heading of 30 over each group and over the first row of a page.
      double extent(int i, bool first) => 50 + (first || i % 4 == 0 ? 30 : 0);
      await pump(
        tester,
        PagedList.table(
          count: 20,
          extentOf: extent,
          pageBuilder: (_, start, end) {
            built.add((start, end));
            return Column(
              children: [
                for (var i = start; i < end; i++) ...[
                  if (i == start || i % 4 == 0) const SizedBox(height: 30),
                  row(i),
                ],
              ],
            );
          },
        ),
      );
      // 344 for the rows: 80 + 50 + 50 + 50 + 80 = 310, and one more row would be 360.
      expect(built.last, (0, 5));
      expect(shown(tester), [0, 1, 2, 3, 4]);
      await tester.tap(find.bySemanticsLabel('העמוד הבא'));
      await tester.pump();
      await tester.pump();
      // 80 + 50 + 50 + 80 + 50 = 310.
      expect(built.last, (5, 10));
      expect(tester.getRect(find.text('שורה 9')).bottom, lessThanOrEqualTo(tester.getRect(find.byType(AppPager)).top));
    });

    testWidgets('a short table has no pager', (tester) async {
      await pump(
        tester,
        PagedList.table(
          count: 7,
          extentOf: (_, _) => 50,
          pageBuilder: (_, start, end) => Column(children: [for (var i = start; i < end; i++) row(i)]),
        ),
      );
      expect(shown(tester), [0, 1, 2, 3, 4, 5, 6]);
      expect(hasPager(tester), isFalse);
    });
  });
}
