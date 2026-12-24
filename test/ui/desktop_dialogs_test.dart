import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// [body] on a page as the app shows it: with the card look on a computer, or on a phone.
Future<void> _pump(WidgetTester tester, Widget Function(BuildContext context) body, {bool phone = false}) async {
  tester.view.physicalSize = phone ? const Size(390, 844) : const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (_, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: DeskScope(desk: phone ? Desk.none : Desk.page, child: child!),
      ),
      home: Scaffold(body: Builder(builder: (context) => Center(child: SizedBox(width: 380, child: body(context))))),
    ),
  );
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

class _DateForm extends StatefulWidget {
  const _DateForm();

  @override
  State<_DateForm> createState() => _DateFormState();
}

class _DateFormState extends State<_DateForm> {
  var _day = DateTime(2026, 5, 14);

  @override
  Widget build(BuildContext context) => AppDateField(
    label: 'תאריך',
    value: _day,
    text: (d) => '${d.day}.${d.month}.${d.year}',
    onChanged: (d) => setState(() => _day = d),
  );
}

void main() {
  group('a date field', () {
    testWidgets('opens the month under itself on a computer, and a click on a day picks it', (tester) async {
      await _pump(tester, (_) => const _DateForm());
      await tester.tap(find.text('14.5.2026'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDateGrid), findsOneWidget);
      expect(tester.getTopLeft(find.byType(AppDateGrid)).dy, greaterThan(tester.getBottomLeft(find.text('14.5.2026')).dy));

      await tester.tap(find.descendant(of: find.byType(AppDateGrid), matching: find.text('20')));
      await tester.pumpAndSettle();
      expect(find.byType(AppDateGrid), findsNothing);
      expect(find.text('20.5.2026'), findsOneWidget);
    });

    testWidgets('is worked by the keys: the arrows walk the days, Enter picks', (tester) async {
      await _pump(tester, (_) => const _DateForm());
      await tester.tap(find.text('14.5.2026'));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      // Hebrew runs right to left: the left arrow is the next day.
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.pageDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.byType(AppDateGrid), findsNothing);
      expect(find.text('22.6.2026'), findsOneWidget);
    });

    testWidgets('Escape closes the month and leaves the dialog it is in', (tester) async {
      await _pump(
        tester,
        (context) => TextButton(onPressed: () => showAppSheet<void>(context, title: 'חסימה', body: const _DateForm()), child: const Text('open')),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('14.5.2026'));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(AppDateGrid), findsNothing);
      expect(find.text('חסימה'), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('חסימה'), findsNothing);
    });

    testWidgets('opens the sheet of wheels on a phone', (tester) async {
      await _pump(tester, (_) => const _DateForm(), phone: true);
      await tester.tap(find.text('14.5.2026'));
      await tester.pumpAndSettle();
      expect(find.byType(AppDateGrid), findsNothing);
      expect(find.byType(ListWheelScrollView), findsWidgets);
    });
  });

  group('Enter in a dialog', () {
    Future<List<bool?>> ask(WidgetTester tester, {required bool destructive}) async {
      final answers = <bool?>[];
      await _pump(
        tester,
        (context) => TextButton(
          onPressed: () async => answers.add(await showAppDialog(context, title: 'לשלוח?', body: 'ההודעה תישלח ללקוח.', confirmLabel: 'אישור', cancelLabel: 'ביטול', destructive: destructive)),
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.enter);
      return answers;
    }

    testWidgets('answers a question', (tester) async => expect(await ask(tester, destructive: false), [true]));

    testWidgets('does not answer one that destroys something', (tester) async {
      expect(await ask(tester, destructive: true), isEmpty);
      expect(find.text('לשלוח?'), findsOneWidget);
    });

    testWidgets('saves from a one-line field, and is a new line in a long text', (tester) async {
      var saved = 0;
      final note = TextEditingController();
      addTearDown(note.dispose);
      await _pump(
        tester,
        (context) => TextButton(
          onPressed: () => showAppSheet<void>(
            context,
            title: 'עריכה',
            body: Column(children: [const AppTextField(label: 'שם'), AppTextArea(label: 'הערה', controller: note)]),
            footer: SheetActions(primaryLabel: 'שמירה', onPrimary: () => saved++),
          ),
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(saved, 0);
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(saved, 1);
    });

    testWidgets('a field that asks for the keyboard gets it when the dialog opens', (tester) async {
      await _pump(
        tester,
        (context) => TextButton(onPressed: () => showAppSheet<void>(context, title: 'לקוח', body: const AppSearchField(autofocus: true, hint: 'חיפוש')), child: const Text('open')),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(tester.state<EditableTextState>(find.byType(EditableText)).widget.focusNode.hasFocus, isTrue);
    });
  });

  testWidgets('a menu opened with the mouse is walked with the arrows and run with what Enter sends in a browser', (tester) async {
    final chosen = <String>[];
    await _pump(
      tester,
      (_) => AppMenuButton(
        entries: [for (final label in ['עריכה', 'העברה']) AppMenuEntry(label: label, icon: AppIcons.edit, onSelected: () => chosen.add(label))],
        builder: (_, toggle) => TextButton(onPressed: toggle, child: const Text('menu')),
      ),
    );
    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    Actions.invoke(FocusManager.instance.primaryFocus!.context!, const ButtonActivateIntent());
    await tester.pumpAndSettle();
    expect(chosen, ['העברה']);
    expect(find.text('עריכה'), findsNothing);

    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('עריכה'), findsNothing);
  });

  testWidgets('a toast stands in the bottom corner of a computer page, away from the side menu', (tester) async {
    await _pump(tester, (context) => TextButton(onPressed: () => AppToast.show(context, 'נשמר'), child: const Text('show')));
    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final at = tester.getCenter(find.text('נשמר'));
    expect(at.dy, greaterThan(800));
    expect(at.dx, lessThan(400));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 2));
  });
}
