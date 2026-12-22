import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/finders.dart';

/// The shared components in each look of the ink, and with less motion on top.
Widget _app(Widget child, InkLook look, {CalmScope calm = CalmScope.nothing, IconLook icons = IconLook.ink}) => MaterialApp(
  theme: AppTheme.light,
  builder: (_, app) => DisplayScope(
    look: DisplayLook(components: look, icons: icons, calm: calm),
    child: app!,
  ),
  home: Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(body: Center(child: child)),
  ),
);

/// Presses [target], and says whether anything still moved a moment after the pressed look was in place.
Future<bool> _stirs(WidgetTester tester, Finder target) async {
  final finger = await tester.startGesture(tester.getCenter(target));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 60));
  final stirs = tester.hasRunningAnimations;
  await finger.up();
  await tester.pumpAndSettle();
  return stirs;
}

void main() {
  group('without ink', () {
    testWidgets('the loading marks are rings and plain shapes', (tester) async {
      await tester.pumpWidget(
        _app(
          const Column(
            children: [
              AppSpinner(),
              AppButton(label: 'שמירה', onPressed: null, loading: true),
              AppSkeleton.line(),
              AppDots(),
              AppProgressBar(value: 0.5),
            ],
          ),
          InkLook.none,
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      final painters = tester.widgetList<CustomPaint>(find.byType(CustomPaint)).map((p) => p.painter);
      expect(painters.where((p) => p is InkSkeletonPainter || p is InkDotsPainter || p is InkBarPainter), isEmpty);
    });

    testWidgets('the top bar is a white surface with a line under the chosen filter, and a plain way back', (tester) async {
      Widget bar(InkLook look) => _app(AppTopBar(title: 'שיחות', tabs: const [AppTabData('הכל'), AppTabData('בוט')], index: 0, onChanged: (_) {}, onBack: () {}), look);
      await tester.pumpWidget(bar(InkLook.none));
      final colors = AppTheme.light.extension<AppColors>()!;
      final surfaces = tester
          .widgetList<DecoratedBox>(find.descendant(of: find.byType(AppTopBar), matching: find.byType(DecoratedBox)))
          .map((d) => d.decoration)
          .whereType<BoxDecoration>();
      expect(surfaces.any((d) => d.color == colors.bgSurface && d.border != null), isTrue);
      expect(find.descendant(of: find.byType(AppBackButton), matching: find.byType(AppIconButton)), findsOneWidget);
      expect(tester.widget<Text>(find.text('הכל')).style!.color, colors.textBrand);

      await tester.pumpWidget(bar(InkLook.regular));
      expect(find.descendant(of: find.byType(AppBackButton), matching: find.byType(AppIconButton)), findsNothing);
    });
  });

  group('icons', () {
    testWidgets('are chosen apart from the components: the stock glyph or the one in ink', (tester) async {
      for (final look in InkLook.values) {
        await tester.pumpWidget(_app(const AppGlyphIcon(AppIcons.chat), look, icons: IconLook.regular));
        expect(tester.widget<Icon>(find.byType(Icon)).icon, AppIcons.chat.regular, reason: '$look');
        await tester.pumpWidget(_app(const AppGlyphIcon(AppIcons.chat), look));
        expect(find.byType(Icon), findsNothing, reason: '$look');
      }
    });

    test('every glyph has a stock one', () {
      for (final g in AppGlyph.all) {
        expect(g.regular.fontFamily, isNotNull, reason: g.asset);
      }
    });
  });

  group('the button', () {
    for (final (look, soft) in [(InkLook.none, false), (InkLook.regular, false), (InkLook.gentle, true), (InkLook.lively, true)]) {
      testWidgets('in the $look look its surface ${soft ? 'gives under the finger' : 'keeps its shape and shows the pressed colour'}', (tester) async {
        var taps = 0;
        await tester.pumpWidget(_app(AppButton(label: 'שמירה', onPressed: () => taps++), look));
        final colors = AppTheme.light.extension<AppColors>()!;
        final finger = await tester.startGesture(tester.getCenter(button('שמירה')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.widget<InkSoft>(find.byType(InkSoft)).color, soft ? colors.actionPrimary : colors.actionPrimaryPressed);
        await finger.up();
        await tester.pumpAndSettle();
        expect(taps, 1);
      });
    }

    testWidgets('comes to rest after it is let go, also when it dripped', (tester) async {
      await tester.pumpWidget(_app(AppButton(label: 'שמירה', onPressed: () {}), InkLook.lively));
      await tester.tap(button('שמירה'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('with less motion no look moves its ink', (tester) async {
    for (final look in InkLook.values) {
      await tester.pumpWidget(_app(AppSwitch(key: ValueKey(look), value: true, onChanged: (_) {}), look, calm: CalmScope.components));
      expect(find.byType(InkSwitchMark), findsNothing, reason: '$look');
    }
  });

  group('what is switched on fills with ink and then rests', () {
    Widget all(bool on, InkLook look) => _app(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSwitch(value: on, onChanged: (_) {}),
          AppCheckbox(value: on, onChanged: (_) {}, label: 'בקשת מקדמה'),
          AppRadio(selected: on),
        ],
      ),
      look,
    );

    for (final look in [InkLook.gentle, InkLook.lively]) {
      testWidgets('$look', (tester) async {
        await tester.pumpWidget(all(false, look));
        expect(tester.hasRunningAnimations, isFalse);
        final sizes = [for (final t in [AppSwitch, AppCheckbox, AppRadio]) tester.getSize(find.byType(t))];
        await tester.pumpWidget(all(true, look));
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pumpAndSettle();
        expect(tester.hasRunningAnimations, isFalse);
        expect([for (final t in [AppSwitch, AppCheckbox, AppRadio]) tester.getSize(find.byType(t))], sizes);
      });
    }

    testWidgets('they take the room the plain ones do', (tester) async {
      Future<List<Size>> sizes(InkLook look) async {
        await tester.pumpWidget(all(true, look));
        await tester.pumpAndSettle();
        return [for (final t in [AppSwitch, AppCheckbox, AppRadio]) tester.getSize(find.byType(t))];
      }

      expect(await sizes(InkLook.lively), await sizes(InkLook.regular));
    });
  });

  testWidgets('a field writes its focused border round itself, and holds what it contains still', (tester) async {
    await tester.pumpWidget(_app(const AppTextField(label: 'שם הלקוח'), InkLook.lively));
    final before = tester.getTopLeft(find.byType(EditableText));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<InkFocusRing>(find.byType(InkFocusRing)).focused, isTrue);
    expect(tester.getTopLeft(find.byType(EditableText)), before);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card spreads ink from the finger and dries when it is let go', (tester) async {
    var opened = 0;
    Widget card(InkLook look) => _app(
      EventBlock(title: 'פרח על הכתף', time: '10:00', status: EventStatus.confirmed, onTap: () => opened++),
      look,
    );
    await tester.pumpWidget(card(InkLook.regular));
    expect(find.byType(InkWash), findsNothing);
    await tester.pumpWidget(card(InkLook.gentle));
    expect(await _stirs(tester, find.byType(EventBlock)), isTrue);
    expect(opened, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('what opens over the page', () {
    Widget opener(InkLook look, void Function(BuildContext) open, {CalmScope calm = CalmScope.nothing}) =>
        _app(Builder(builder: (context) => AppButton(label: 'פתיחה', onPressed: () => open(context))), look, calm: calm);

    for (final look in InkLook.values) {
      testWidgets('a dialog can be read, answered and closed in the $look look', (tester) async {
        bool? answer;
        await tester.pumpWidget(opener(look, (c) async => answer = await showAppDialog(c, title: 'לבטל את התור?', body: 'התור יבוטל.', confirmLabel: 'ביטול התור', cancelLabel: 'חזרה', destructive: true)));
        await tester.tap(button('פתיחה'));
        await tester.pumpAndSettle();
        expect(find.text('התור יבוטל.').hitTestable(), findsOneWidget);
        expect(find.byType(InkDialogCard), look.flows ? findsOneWidget : findsNothing);
        await tester.tap(button('ביטול התור'));
        await tester.pumpAndSettle();
        expect(answer, isTrue);
        expect(find.text('התור יבוטל.'), findsNothing);
      });

      testWidgets('a sheet opens to its full height and closes with a drag in the $look look', (tester) async {
        await tester.pumpWidget(opener(look, (c) => showAppSheet<void>(c, title: 'מה מוסיפים ליומן?', body: const SizedBox(height: 200, child: Text('תוכן')))));
        await tester.tap(button('פתיחה'));
        await tester.pumpAndSettle();
        expect(find.byType(InkSheetSurface), look.flows ? findsOneWidget : findsNothing);
        expect(tester.getBottomLeft(find.byType(ElasticSheetWrapper)).dy, closeTo(600, 1));
        expect(tester.hasRunningAnimations, isFalse);
        await tester.fling(find.text('מה מוסיפים ליומן?'), const Offset(0, 300), 1500);
        await tester.pumpAndSettle();
        expect(find.text('תוכן'), findsNothing);
      });

      testWidgets('a toast says what it has to and leaves in the $look look', (tester) async {
        await tester.pumpWidget(opener(look, (c) => AppToast.show(c, 'התור נקבע')));
        await tester.tap(button('פתיחה'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(find.text('התור נקבע'), findsOneWidget);
        expect(find.byType(InkToastCard), look.flows ? findsOneWidget : findsNothing);
        await tester.pump(const Duration(seconds: 3));
        for (var i = 0; i < 100; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(find.text('התור נקבע'), findsNothing);
      });
    }

    testWidgets('with less motion they come in as the plain ones', (tester) async {
      await tester.pumpWidget(opener(InkLook.lively, (c) => showAppDialog(c, title: 'לבטל?', body: 'התור יבוטל.', confirmLabel: 'כן'), calm: CalmScope.everything));
      await tester.tap(button('פתיחה'));
      await tester.pumpAndSettle();
      expect(find.byType(InkDialogCard), findsNothing);
      expect(find.text('התור יבוטל.'), findsOneWidget);
    });
  });
}
