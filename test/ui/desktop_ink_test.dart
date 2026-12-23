import 'package:companion/app/launch_loader.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/brand/ink_badge.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The ink made for a computer's window: the opening and signing in end in the side navigation, the parts of a page arrive
/// from its side, and boxes swell out of what opened them.
const _window = Size(1440, 900);
const _items = [
  SideNavItemData(icon: AppIcons.chat, label: 'שיחות'),
  SideNavItemData(icon: AppIcons.calendar, label: 'יומן'),
  SideNavItemData(icon: AppIcons.folder, label: 'פרויקטים'),
];

Widget _host(Widget child, DisplayLook look) => MaterialApp(
  theme: AppTheme.light,
  builder: (_, app) => DisplayScope(look: look, child: app!),
  home: Directionality(textDirection: TextDirection.rtl, child: child),
);

Widget _app(GlobalKey<SideNavigationState> side, {int index = 0, ValueChanged<int>? onChanged, List<SideNavItemData> items = _items}) => Material(
  child: PageArrival(
    page: index,
    child: Row(
      children: [
        SideNavigation(key: side, items: items, index: index, onChanged: onChanged ?? (_) {}, profileName: 'דנה', profileInitials: 'ד'),
        Expanded(
          child: ArrivingPart(key: ValueKey(index), child: Center(child: Text('עמוד $index'))),
        ),
      ],
    ),
  ),
);

void _size(WidgetTester tester, [Size size = _window]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _wait(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

double _opacity(WidgetTester tester, Finder of) =>
    tester.widgetList<Opacity>(find.ancestor(of: of, matching: find.byType(Opacity))).fold(1, (all, o) => all * o.opacity);

void main() {
  group('the opening', () {
    Future<List<String>> run(WidgetTester tester, GlobalKey<SideNavigationState> side, DisplayLook look, {InkTarget? Function(RenderBox)? target}) async {
      final video = ValueNotifier(true);
      addTearDown(video.dispose);
      final told = <String>[];
      await tester.pumpWidget(
        _host(
          LaunchLoader(
            videoDone: video,
            loading: () => false,
            target: target ?? (space) => navigationPlace(space, side: side),
            onGone: () => told.add('gone'),
            child: _app(side),
          ),
          look,
        ),
      );
      return told;
    }

    final loader = find.byType(AppLoader);

    testWidgets('the badge flies to the logo at the head of the side navigation, and the ink runs down from there', (tester) async {
      _size(tester);
      final side = GlobalKey<SideNavigationState>();
      final told = await run(tester, side, const DisplayLook());
      await _wait(tester, 2000);
      final badge = find.byType(InkBadge);
      expect(tester.getCenter(badge), _window.center(Offset.zero));
      // On its way the navigation is not there yet.
      await _wait(tester, 800);
      expect(loader, findsOneWidget);
      expect(_opacity(tester, find.byType(SideNavItem).first), 0);
      final home = side.currentState!.logoIn(tester.renderObject(find.byType(LaunchLoader)) as RenderBox);
      for (var i = 0; i < 60 && told.isEmpty; i++) {
        final flying = tester.getCenter(badge);
        expect(flying.dx, inInclusiveRange(_window.width / 2 - 1, home.center.dx + 1));
        await _wait(tester, 16);
      }
      expect(told, ['gone']);
      await tester.pump();
      expect(loader, findsNothing);
      // It landed where the navigation has its logo.
      expect(tester.getRect(find.descendant(of: find.byType(SideNavigation), matching: find.byType(LogoMark)).first), home);
      expect(_opacity(tester, find.byType(SideNavItem).first), 1);
      await _wait(tester, 6000);
      expect(find.text('יומן'), findsOneWidget);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('gentle: the screen fades and the navigation comes up', (tester) async {
      _size(tester);
      final side = GlobalKey<SideNavigationState>();
      final told = await run(tester, side, const DisplayLook(signIn: InkLook.gentle, components: InkLook.gentle));
      var low = 0.0;
      final row = find.byType(SideNavItem).first;
      final rest = tester.getTopLeft(row).dy;
      for (var i = 0; i < 200 && told.isEmpty; i++) {
        await _wait(tester, 16);
        low = low < tester.getTopLeft(row).dy - rest ? tester.getTopLeft(row).dy - rest : low;
      }
      expect(told, ['gone']);
      expect(low, inExclusiveRange(4, 15));
      await _wait(tester, 4000);
      expect(tester.getTopLeft(row).dy, rest);
      expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    });

    testWidgets('with the plain navigation, and with nowhere to go, the screen just goes', (tester) async {
      _size(tester);
      for (final (look, target) in [
        (const DisplayLook(navigation: NavLook.plain), null),
        (const DisplayLook(), (RenderBox _) => null),
      ]) {
        final told = await run(tester, GlobalKey<SideNavigationState>(), look, target: target);
        await _wait(tester, 5200);
        expect(told, ['gone']);
        expect(_opacity(tester, find.byType(SideNavItem).first), 1);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('the side navigation', () {
    testWidgets('comes out whole after every kind of ink, also when it goes in the middle of one', (tester) async {
      _size(tester);
      for (final start in <void Function(InkVessel)>[(v) => v.runDown(), (v) => v.sink(speed: 80), (v) => v.rise()]) {
        final side = GlobalKey<SideNavigationState>();
        await tester.pumpWidget(_host(_app(side), const DisplayLook()));
        await tester.pump();
        side.currentState!.hold();
        await tester.pump();
        expect(_opacity(tester, find.byType(SideNavItem).first), 0);
        start(side.currentState!);
        await _wait(tester, 6000);
        expect(_opacity(tester, find.byType(SideNavItem).first), 1);
        expect(find.text('יומן'), findsOneWidget);
        expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
        final state = side.currentState!;
        start(state);
        await _wait(tester, 200);
        await tester.pumpWidget(const SizedBox());
        start(state);
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('lets the blot run to the row that is chosen, and nothing reads the rows twice', (tester) async {
      _size(tester);
      final semantics = tester.ensureSemantics();
      final colors = AppTheme.light.extension<AppColors>()!, side = GlobalKey<SideNavigationState>();
      Color of(String label) => tester.widget<Text>(find.descendant(of: find.byType(SideNavItem), matching: find.text(label))).style!.color!;
      await tester.pumpWidget(_host(_app(side), const DisplayLook()));
      await tester.pumpAndSettle();
      expect(of('שיחות'), colors.textOnPrimary);
      await tester.pumpWidget(_host(_app(side, index: 1), const DisplayLook()));
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('יומן'), findsNWidgets(2), reason: 'painted once more, light, over the ink');
      expect(find.semantics.byLabel(RegExp('יומן')), findsOne);
      await tester.pumpAndSettle();
      expect(find.text('יומן'), findsOneWidget);
      expect(of('יומן'), colors.textOnPrimary);
      expect(of('שיחות'), isNot(colors.textOnPrimary));
      semantics.dispose();
    });

    testWidgets('leaves a wash under the mouse that costs nothing at rest', (tester) async {
      _size(tester);
      await tester.pumpWidget(_host(_app(GlobalKey<SideNavigationState>()), const DisplayLook()));
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('יומן')));
      await tester.pump();
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('scrolls its rows in a low window, and the mark still runs', (tester) async {
      _size(tester, const Size(1366, 420));
      final side = GlobalKey<SideNavigationState>(), many = [for (var i = 0; i < 12; i++) SideNavItemData(icon: AppIcons.chat, label: 'שורה $i')];
      await tester.pumpWidget(_host(_app(side, items: many), const DisplayLook()));
      await tester.pumpAndSettle();
      await tester.drag(find.text('שורה 3'), const Offset(0, -220));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_host(_app(side, items: many, index: 6), const DisplayLook()));
      await _wait(tester, 100);
      expect(find.text('שורה 6'), findsNWidgets(2));
      final both = [for (final e in find.text('שורה 6').evaluate()) tester.getTopLeft(find.byElementPredicate((x) => x == e)).dy];
      expect(both.first, moreOrLessEquals(both.last, epsilon: 2));
      await _wait(tester, 4000);
      expect(tester.takeException(), isNull);
    });
  });

  group('the parts of a page', () {
    testWidgets('arrive from the side of the navigation, and are simply there in the still looks', (tester) async {
      _size(tester);
      for (final look in const [DisplayLook(), DisplayLook(components: InkLook.gentle), DisplayLook(components: InkLook.regular), DisplayLook(calm: CalmScope.everything)]) {
        final side = GlobalKey<SideNavigationState>(), flows = look.components.flows && !look.componentsCalm;
        await tester.pumpWidget(_host(_app(side), look));
        await tester.pumpAndSettle();
        await tester.pumpWidget(_host(_app(side, index: 1), look));
        final page = find.text('עמוד 1');
        expect(_opacity(tester, page), flows ? 0 : 1, reason: 'the first frame, $look');
        await _wait(tester, 160);
        if (flows) expect(_opacity(tester, page), inExclusiveRange(0, 1));
        await tester.pumpAndSettle();
        expect(_opacity(tester, page), 1);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('outside a computer\'s frame are only themselves', (tester) async {
      await tester.pumpWidget(_host(const ArrivingPart(child: Text('לבד')), const DisplayLook()));
      expect(find.ancestor(of: find.text('לבד'), matching: find.byType(AnimatedBuilder)).evaluate().where((e) => find.descendant(of: find.byType(ArrivingPart), matching: find.byWidget(e.widget)).evaluate().isNotEmpty), isEmpty);
    });
  });

  testWidgets('a box swells out of where it was asked for, and ends at its own size', (tester) async {
    _size(tester);
    for (final look in const [DisplayLook(), DisplayLook(components: InkLook.gentle), DisplayLook(components: InkLook.none)]) {
      await tester.pumpWidget(
        _host(
          const Center(
            child: InkSwell(color: Colors.white, radius: 16, from: Offset(200, 40), child: SizedBox(width: 400, height: 300, child: Text('חיפוש'))),
          ),
          look,
        ),
      );
      final text = find.text('חיפוש');
      expect(_opacity(tester, text), look.components.flows ? 0 : 1);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(_opacity(tester, text), 1);
      expect(tester.getSize(find.byType(InkSwell)), const Size(400, 300));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a list row is washed in ink where ink flows, and takes a plain tint elsewhere', (tester) async {
    _size(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await tester.pumpWidget(_host(Material(child: Column(children: [AppListRow(title: 'דנה', onTap: () {})])), const DisplayLook()));
    await mouse.moveTo(tester.getCenter(find.text('דנה')));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await mouse.moveTo(const Offset(5, 800));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
