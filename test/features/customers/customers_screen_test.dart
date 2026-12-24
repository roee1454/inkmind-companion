import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/features/customers/data/customer_models.dart' show CustomerSort;
import 'package:companion/features/customers/screens/customers_screen.dart';
import 'package:companion/features/customers/state/customers_state.dart';
import 'package:companion/features/customers/widgets/customer_widgets.dart';
import 'package:companion/features/onboarding/state/setup_state.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';

const _desktop = Size(1440, 900);
const _phone = Size(390, 844);

/// The offline server answers on the real clock, and its files are real I/O: a few turns of both.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps the customers page over the offline server with the studio of [preset].
Future<ProviderContainer> _pump(WidgetTester tester, {required Size size, String preset = 'standard'}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    for (final path in manifest.listAssets()) {
      if (path.startsWith('assets/mock/') && path.endsWith('.json')) await rootBundle.loadString(path);
    }
  });
  final client = ApiClient(
    config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
    session: const NoSession(),
    adapter: MockApiAdapter(latency: Duration.zero, presetId: preset),
  );
  final container = ProviderContainer(overrides: [apiClientProvider.overrideWithValue(client), visibleSetupProvider.overrideWithValue(null)]);
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        // The test font is as wide as it is tall, about twice a real letter: at full size a phone number does not fit
        // beside the badges of a row. Scaled, a row's words take the room they take in the app.
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(0.6)), child: child!),
        home: const CustomersScreen(),
      ),
    ),
  );
  await _settle(tester);
  return container;
}

/// The customers on the open page, top to bottom.
List<String> _onPage(WidgetTester tester) {
  final rows = find.byType(CustomerRow).hitTestable().evaluate().toList()..sort((a, b) => tester.getRect(find.byWidget(a.widget)).top.compareTo(tester.getRect(find.byWidget(b.widget)).top));
  return [for (final e in rows) (e.widget as CustomerRow).customer.id];
}

void main() {
  group('on a computer', () {
    testWidgets('a list that fits the window has no pager', (tester) async {
      // The head and fourteen rows of 61: a window of 900 cuts them into two pages.
      await _pump(tester, size: const Size(1440, 1200));
      expect(_onPage(tester), hasLength(14), reason: 'the seeded studio has 14 customers, and they fit');
      expect(pagerShown(tester), isFalse);
    });

    testWidgets('a long list is in pages that fit the window, and the next page goes on where the first stopped', (tester) async {
      final container = await _pump(tester, size: _desktop, preset: 'many_projects');
      expectPageFits(tester);
      final loaded = [for (final c in container.read(visibleCustomersProvider)!) c.id];
      final first = _onPage(tester);
      expect(first, loaded.take(first.length), reason: 'the first page opens on the first customers');
      expect(pagerOf(tester).page, 0);

      await nextPage(tester);
      await _settle(tester);
      expectPageFits(tester);
      final second = _onPage(tester);
      expect(second, loaded.skip(first.length).take(second.length), reason: 'no customer is skipped and none is on two pages');
      expect(pagerOf(tester).page, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the last loaded page asks for the next customers, and the pager grows', (tester) async {
      final container = await _pump(tester, size: _desktop, preset: 'many_projects');
      final before = container.read(customerListProvider).value!.items.length;
      expect(container.read(customerListProvider).value!.hasMore, isTrue);
      expect(pagerOf(tester).more, isTrue, reason: 'the pager shows that the list goes on');
      final pages = pagerOf(tester).pages;

      await tester.tap(find.descendant(of: find.byType(AppPager), matching: find.text('$pages')));
      await _settle(tester);
      expect(container.read(customerListProvider).value!.items.length, greaterThan(before));
      expect(pagerOf(tester).pages, greaterThan(pages));
      expectPageFits(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a search starts again from the first page', (tester) async {
      final container = await _pump(tester, size: _desktop, preset: 'many_projects');
      await nextPage(tester);
      await _settle(tester);
      expect(pagerOf(tester).page, 1);
      container.read(customerQueryProvider.notifier).set('05');
      await _settle(tester);
      expect(pagerOf(tester).page, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('the head of the list on a computer', () {
    testWidgets('filters and sorts from two menus under the search', (tester) async {
      final container = await _pump(tester, size: _desktop);
      expect(find.byType(AppSearchField), findsOneWidget, reason: 'the search is always open');
      await tester.tap(find.bySemanticsLabel('סינון: הכל'));
      await _settle(tester);
      await tester.tap(find.text('VIP'));
      await _settle(tester);
      expect(container.read(customerFilterProvider), CustomerFilter.vip);
      expect(find.bySemanticsLabel('סינון: VIP'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('מיון: אחרונים תחילה'));
      await _settle(tester);
      await tester.tap(find.text('לפי שם'));
      await _settle(tester);
      expect(container.read(customerSortProvider), CustomerSort.name);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a studio without customers is one card with one thing to do', (tester) async {
      await _pump(tester, size: _desktop, preset: 'empty_studio');
      expect(find.byType(MasterDetail), findsNothing);
      expect(find.byType(AppSearchField), findsNothing);
      expect(find.text('הוספת לקוח'), findsOneWidget);
    });

    testWidgets('a first load that fails says so and offers another try', (tester) async {
      await _pump(tester, size: _desktop, preset: 'server_errors');
      expect(find.text('לא הצלחנו לטעון את הלקוחות'), findsOneWidget);
      expect(find.text('ניסיון חוזר'), findsOneWidget);
    });
  });

  testWidgets('a phone keeps one scrolling list', (tester) async {
    await _pump(tester, size: _phone, preset: 'many_projects');
    expect(find.byType(PagedList), findsNothing);
    expect(find.byType(AppPager), findsNothing);
    expect(find.byType(CustomerRow), findsWidgets);
  });
}
