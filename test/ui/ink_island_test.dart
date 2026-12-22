import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Ink that looks as it does in the app but does not move by itself, so what stands where can be measured.
const _still = DisplayLook(components: InkLook.regular);

Widget _app(Widget child, {Brightness brightness = Brightness.light, bool reduced = false, Size size = const Size(390, 844), DisplayLook look = _still}) => MediaQuery(
  data: MediaQueryData(size: size, disableAnimations: reduced),
  child: MaterialApp(
    theme: brightness == Brightness.light ? AppTheme.light : AppTheme.dark,
    builder: (_, app) => DisplayScope(look: look, child: app!),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  ),
);

Iterable<T> _painters<T extends CustomPainter>(WidgetTester tester, Type within) sync* {
  for (final p in tester.widgetList<CustomPaint>(find.descendant(of: find.byType(within), matching: find.byType(CustomPaint)))) {
    if (p.painter is T) yield p.painter! as T;
    if (p.foregroundPainter is T) yield p.foregroundPainter! as T;
  }
}

/// The blot of [within]: the indicator under its chosen item.
Finder _blot(Type within) => find.descendant(of: find.byType(within), matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter is InkBlotPainter));

/// The test window as a phone's screen.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _tabs = [AppTabData('הכל'), AppTabData('בוט'), AppTabData('צוות'), AppTabData('סגורות')];

const _items = [
  AppNavItem(icon: AppIcons.chat, label: 'שיחות', count: 3),
  AppNavItem(icon: AppIcons.calendar, label: 'יומן'),
  AppNavItem(icon: AppIcons.folder, label: 'פרויקטים'),
  AppNavItem(icon: AppIcons.more, label: 'עוד'),
];

void main() {
  group('the island\'s outline', () {
    test('stays within its roughness of the box, all the way round', () {
      const box = Rect.fromLTWH(0, 0, 366, 66);
      for (final seed in [0.0, 1.3, 5.0]) {
        final bounds = inkIslandPath(box, 30, rough: 1.3, seed: seed).getBounds();
        expect(bounds.left, inInclusiveRange(-1.4, 1.4));
        expect(bounds.top, inInclusiveRange(-1.4, 1.4));
        expect(bounds.right, inInclusiveRange(box.right - 1.4, box.right + 1.4));
        expect(bounds.bottom, inInclusiveRange(box.bottom - 1.4, box.bottom + 1.4));
      }
    });

    test('a box smaller than its corners is still a closed shape inside itself', () {
      final path = inkIslandPath(const Rect.fromLTWH(0, 0, 40, 40), 60, rough: 0.9, step: 7);
      expect(path.getBounds().width, inInclusiveRange(38, 42));
      expect(path.contains(const Offset(20, 20)), isTrue);
      expect(path.contains(const Offset(1, 1)), isFalse, reason: 'the corner is rounded off');
    });
  });

  group('the navigation island', () {
    Widget page(ValueNotifier<int> index, {DisplayLook look = _still, VoidCallback? onPage, EdgeInsets viewPadding = EdgeInsets.zero, void Function(double)? room}) => MediaQuery(
      data: MediaQueryData(size: const Size(390, 844), padding: viewPadding, viewPadding: viewPadding),
      child: MaterialApp(
        theme: AppTheme.light,
        builder: (_, app) => DisplayScope(look: look, child: app!),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: ValueListenableBuilder<int>(
            valueListenable: index,
            builder: (_, i, _) => Scaffold(
              extendBody: true,
              body: Builder(
                builder: (context) {
                  room?.call(MediaQuery.paddingOf(context).bottom);
                  return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onPage, child: const SizedBox.expand());
                },
              ),
              bottomNavigationBar: AppBottomNav(items: _items, index: i, onChanged: (v) => index.value = v),
            ),
          ),
        ),
      ),
    );

    testWidgets('floats: the page shows beside it and under it, and tells the page how much room it takes', (tester) async {
      _phone(tester);
      var room = 0.0;
      await tester.pumpWidget(page(ValueNotifier(0), room: (v) => room = v));
      final island = tester.getRect(find.descendant(of: find.byType(AppBottomNav), matching: find.byType(ScrubbableNavWrapper)));
      expect(island.left, AppBottomNav.margin);
      expect(island.right, 390 - AppBottomNav.margin);
      expect(island.height, AppBottomNav.islandHeight);
      expect(844 - island.bottom, AppBottomNav.margin);
      expect(room, greaterThanOrEqualTo(AppBottomNav.islandHeight + AppBottomNav.margin), reason: 'a list ends above the island');
    });

    testWidgets('sits above the home indicator without leaving a band of its full height', (tester) async {
      _phone(tester);
      await tester.pumpWidget(page(ValueNotifier(0), viewPadding: const EdgeInsets.only(bottom: 34)));
      final island = tester.getRect(find.descendant(of: find.byType(AppBottomNav), matching: find.byType(ScrubbableNavWrapper)));
      expect(844 - island.bottom, inInclusiveRange(20, 28));
    });

    testWidgets('a touch beside the island reaches the page under it, a touch on it picks an item', (tester) async {
      _phone(tester);
      final index = ValueNotifier(0);
      var page_ = 0;
      await tester.pumpWidget(page(index, onPage: () => page_++));
      final island = tester.getRect(find.descendant(of: find.byType(AppBottomNav), matching: find.byType(ScrubbableNavWrapper)));
      // In the margin beside the island, and in the fade above it.
      await tester.tapAt(Offset(4, island.center.dy));
      await tester.tapAt(Offset(195, island.top - 20));
      await tester.tapAt(Offset(195, island.bottom + 6));
      expect(page_, 3);
      expect(index.value, 0);
      await tester.tapAt(tester.getCenter(find.text('יומן')));
      await tester.pumpAndSettle();
      expect(index.value, 1);
      expect(page_, 3);
    });

    testWidgets('the chosen item stands on a dark blot, light on it; the others are quiet on the white', (tester) async {
      final index = ValueNotifier(0);
      await tester.pumpWidget(page(index));
      Color label(String text) => tester.widget<Text>(find.text(text)).style!.color!;
      final colors = AppTheme.light.extension<AppColors>()!;
      expect(tester.getCenter(_blot(AppBottomNav)).dx, closeTo(tester.getCenter(find.text('שיחות')).dx, 1));
      expect(tester.getSize(_blot(AppBottomNav)), AppBottomNav.blot);
      expect(label('שיחות'), colors.textOnPrimary);
      expect(label('יומן'), colors.textSecondary);

      index.value = 2;
      await tester.pumpAndSettle();
      expect(tester.getCenter(_blot(AppBottomNav)).dx, closeTo(tester.getCenter(find.text('פרויקטים')).dx, 1));
      expect(label('פרויקטים'), colors.textOnPrimary);
      expect(label('שיחות'), colors.textSecondary);
    });

    testWidgets('is the surface colour in both themes, wet with the text\'s ink along its lower edge', (tester) async {
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(_app(Align(alignment: Alignment.bottomCenter, child: AppBottomNav(items: _items, index: 0, onChanged: (_) {})), brightness: brightness));
        await tester.pumpAndSettle();
        final colors = (brightness == Brightness.light ? AppTheme.light : AppTheme.dark).extension<AppColors>()!;
        final island = _painters<InkWetIslandPainter>(tester, AppBottomNav).single;
        expect(island.surface, colors.bgSurface, reason: '$brightness');
        expect(island.ink, colors.textBrand);
        expect(island.island.wet, greaterThan(0));
      }
    });

    testWidgets('without ink it is a white bar the width of the screen, with a pill behind the icon and no ink at all', (tester) async {
      _phone(tester);
      final index = ValueNotifier(0);
      await tester.pumpWidget(page(index, look: const DisplayLook(navigation: NavLook.plain)));
      final bar = tester.getRect(find.byType(AppBottomNav));
      expect((bar.left, bar.right, bar.bottom), (0.0, 390.0, 844.0));
      expect(_painters<InkWetIslandPainter>(tester, AppBottomNav), isEmpty);
      expect(_painters<InkBlotPainter>(tester, AppBottomNav), isEmpty);
      final colors = AppTheme.light.extension<AppColors>()!;
      expect(tester.widget<Text>(find.text('שיחות')).style!.color, colors.textBrand);
      await tester.tapAt(tester.getCenter(find.text('יומן')));
      await tester.pumpAndSettle();
      expect(index.value, 1);
    });
  });

  group('the top bar', () {
    Widget bar(ValueNotifier<int> index) => Align(
      alignment: Alignment.topCenter,
      child: ValueListenableBuilder<int>(
        valueListenable: index,
        builder: (_, i, _) => AppTopBar(title: 'שיחות', tabs: _tabs, index: i, onChanged: (v) => index.value = v),
      ),
    );

    testWidgets('has no surface of its own: nothing is painted behind the name', (tester) async {
      await tester.pumpWidget(_app(bar(ValueNotifier(0))));
      expect(find.descendant(of: find.byType(AppTopBar), matching: find.byType(ColoredBox)), findsNothing);
      final decorated = tester.widgetList<Container>(find.descendant(of: find.byType(AppTopBar), matching: find.byType(Container))).where((c) => c.decoration != null);
      expect(decorated, hasLength(1), reason: 'only the filters\' capsule has a surface');
    });

    testWidgets('a page of the navigation says its name larger than a page one level down', (tester) async {
      await tester.pumpWidget(_app(Column(children: [AppTopBar(tabs: const [AppTabData('שיחות')], index: 0, onChanged: (_) {})])));
      final root = tester.widget<Text>(find.text('שיחות')).style!.fontSize!;
      await tester.pumpWidget(_app(Column(children: [AppTopBar(tabs: const [AppTabData('הגדרות')], index: 0, onChanged: (_) {}, onBack: () {})])));
      final sub = tester.widget<Text>(find.text('הגדרות')).style!.fontSize!;
      expect(root, greaterThan(sub));
      expect(sub, AppText.titleLarge.fontSize);
    });

    testWidgets('the filters float in a capsule, and the chosen one stands on a blot that follows the choice', (tester) async {
      _phone(tester);
      final index = ValueNotifier(0);
      await tester.pumpWidget(_app(bar(index)));
      Color label(String text) => tester.widget<Text>(find.text(text)).style!.color!;
      final colors = AppTheme.light.extension<AppColors>()!;
      final capsule = tester.getRect(find.descendant(of: find.byType(AppTopBar), matching: find.byType(ScrubbableNavWrapper)));
      expect(capsule.left, greaterThanOrEqualTo(Space.lg), reason: 'the page shows beside the capsule');
      expect(capsule.right, lessThanOrEqualTo(390 - Space.lg));
      expect(tester.getCenter(_blot(AppTopBar)).dx, closeTo(tester.getCenter(find.text('הכל')).dx, 1));
      expect(capsule.contains(tester.getRect(_blot(AppTopBar)).topLeft), isTrue);
      expect(capsule.contains(tester.getRect(_blot(AppTopBar)).bottomRight), isTrue);
      expect(label('הכל'), colors.textOnPrimary);
      expect(label('בוט'), colors.textSecondary);

      await tester.tapAt(tester.getCenter(find.text('צוות')));
      await tester.pumpAndSettle();
      expect(index.value, 2);
      expect(tester.getCenter(_blot(AppTopBar)).dx, closeTo(tester.getCenter(find.text('צוות')).dx, 1));
      expect(label('צוות'), colors.textOnPrimary);
    });

    testWidgets('the way back is a small island of ink that goes back, and says so to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      var back = 0;
      await tester.pumpWidget(_app(Column(children: [AppTopBar(tabs: const [AppTabData('הגדרות')], index: 0, onChanged: (_) {}, onBack: () => back++)])));
      final island = _painters<InkIslandPainter>(tester, AppTopBar).single;
      expect(island.splash, isNotNull);
      expect(island.dripAt, isNull);
      await tester.tap(find.bySemanticsLabel('חזרה'));
      await tester.pumpAndSettle();
      expect(back, 1);
      // The name is read on its own, not merged with the button.
      expect(find.bySemanticsLabel('הגדרות'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a bar without a way back has no ink island', (tester) async {
      await tester.pumpWidget(_app(bar(ValueNotifier(0))));
      expect(_painters<InkIslandPainter>(tester, AppTopBar), isEmpty);
    });
  });

  group('the side navigation', () {
    const items = [SideNavItemData(icon: AppIcons.chat, label: 'שיחות'), SideNavItemData(icon: AppIcons.calendar, label: 'יומן')];

    Widget side(int index, {bool reduced = false, Brightness brightness = Brightness.light}) => _app(
      Align(alignment: AlignmentDirectional.centerStart, child: SideNavigation(items: items, index: index, onChanged: (_) {}, profileName: 'דנה', profileRole: 'בעלים', profileInitials: 'ד')),
      size: const Size(1280, 800),
      reduced: reduced,
      brightness: brightness,
    );

    void desktop(WidgetTester tester) {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('is a white island with the page showing all around it, wet along its lower edge in both themes', (tester) async {
      desktop(tester);
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(side(0, brightness: brightness));
        await tester.pumpAndSettle();
        final colors = (brightness == Brightness.light ? AppTheme.light : AppTheme.dark).extension<AppColors>()!;
        final island = _painters<InkWetIslandPainter>(tester, SideNavigation).single;
        expect(island.surface, colors.bgSurface, reason: '$brightness');
        expect(island.ink, colors.textBrand);
        final box = tester.getRect(find.byType(SideNavigation));
        final row = tester.getRect(find.byType(SideNavItem).first);
        expect(box.width, SideNavigation.islandWidth);
        expect(row.left - box.left, greaterThanOrEqualTo(SideNavigation.margin));
        expect(box.right - row.right, greaterThanOrEqualTo(SideNavigation.margin));
        expect(tester.widget<Text>(find.text('דנה')).style!.color, colors.textPrimary);
      }
    });

    testWidgets('only the chosen row stands on a blot, light on dark', (tester) async {
      desktop(tester);
      await tester.pumpWidget(side(0));
      await tester.pumpAndSettle();
      expect(_painters<InkBlotPainter>(tester, SideNavigation).map((b) => b.shown), [1, 0]);
      final colors = AppTheme.light.extension<AppColors>()!;
      expect(tester.widget<Text>(find.text('שיחות')).style!.color, colors.textOnPrimary);
      expect(tester.widget<Text>(find.text('יומן')).style!.color, isNot(colors.textOnPrimary));
    });

    testWidgets('choosing another row soaks its blot in; with less motion it is simply there', (tester) async {
      desktop(tester);
      await tester.pumpWidget(side(0));
      await tester.pumpAndSettle();
      await tester.pumpWidget(side(1));
      await tester.pump(const Duration(milliseconds: 80));
      expect(_painters<InkBlotPainter>(tester, SideNavigation).last.shown, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_painters<InkBlotPainter>(tester, SideNavigation).map((b) => b.shown), [0, 1]);

      await tester.pumpWidget(side(0, reduced: true));
      await tester.pump();
      await tester.pump();
      expect(_painters<InkBlotPainter>(tester, SideNavigation).map((b) => b.shown), [1, 0]);
    });
  });
}
