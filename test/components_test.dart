import 'dart:math' as math;

import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'support/finders.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(600, 1400);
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
      home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)),
    ),
  );
  await tester.pump();
}

/// Looping animations never settle, so advance time in fixed steps.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('tapping the row after the selected one moves a wheel to it', (tester) async {
    int? picked;
    await _pump(
      tester,
      SizedBox(
        height: wheelHeight,
        child: WheelColumn(
          itemCount: 30,
          selectedIndex: 10,
          labelOf: (i) => 'ערך $i',
          onChanged: (i) => picked = i,
        ),
      ),
    );
    await tester.tap(find.text('ערך 11'));
    await _settle(tester);
    expect(picked, 11);
  });

  testWidgets('time picker sheet returns the confirmed time, null on cancel', (tester) async {
    TimeOfDay? result;
    var asked = false;
    await _pump(
      tester,
      Builder(
        builder: (context) => AppButton(
          label: 'פתח',
          onPressed: () async {
            result = await showAppTimePicker(context, initial: const TimeOfDay(hour: 14, minute: 30));
            asked = true;
          },
        ),
      ),
    );
    await tester.tap(find.text('פתח'));
    await _settle(tester);
    await tester.tap(find.text('15').first);
    await _settle(tester);
    await tester.tap(find.text('אישור'));
    await _settle(tester);
    expect(asked, isTrue);
    expect(result, const TimeOfDay(hour: 15, minute: 30));

    asked = false;
    await tester.tap(find.text('פתח'));
    await _settle(tester);
    await tester.tap(find.text('ביטול'));
    await _settle(tester);
    expect(asked, isTrue);
    expect(result, isNull);
  });

  testWidgets('date wheel keeps the day inside a shorter month', (tester) async {
    DateTime? last;
    await _pump(
      tester,
      DateWheel(
        value: DateTime(2026, 1, 31),
        firstYear: 2025,
        lastYear: 2028,
        onChanged: (d) => last = d,
      ),
    );
    // February has 28 days in 2026: tap the month after January.
    await tester.tap(find.text('פברואר'));
    await _settle(tester);
    expect(last, DateTime(2026, 2, 28));
  });

  testWidgets('client messages start on the reading side, staff messages end there', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          MessageBubble(text: 'שלום מהלקוח', sender: MessageSender.client, time: '10:00'),
          MessageBubble(text: 'תשובה מהצוות', sender: MessageSender.staff, time: '10:01'),
        ],
      ),
    );
    final client = tester.getCenter(find.text('שלום מהלקוח')).dx;
    final staff = tester.getCenter(find.text('תשובה מהצוות')).dx;
    expect(client, greaterThan(staff)); // right to left: start is the right side
  });

  testWidgets('composer sends trimmed text and clears, send is off while empty', (tester) async {
    final sent = <String>[];
    await _pump(tester, ComposerBar(onSend: sent.add));

    await tester.tap(find.bySemanticsLabel('שליחה'));
    await tester.pump();
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextField), '  היי  ');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('שליחה'));
    await tester.pump();
    expect(sent, ['היי']);
    expect(find.text('היי'), findsNothing);
  });

  testWidgets('with a physical keyboard Enter sends and Shift+Enter starts a new line', (tester) async {
    final sent = <String>[];
    await _pump(tester, ComposerBar(onSend: sent.add));
    await tester.showKeyboard(find.byType(TextField));
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'שורה', selection: TextSelection.collapsed(offset: 4)));
    await tester.pump();

    // Shift+Enter: the new line stays.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'שורה\n', selection: TextSelection.collapsed(offset: 5)));
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(sent, isEmpty);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'שורה\nשתיים', selection: TextSelection.collapsed(offset: 10)));
    await tester.pump();

    // Enter alone: sends what was written, without the new line it typed.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: 'שורה\nשתיים\n', selection: TextSelection.collapsed(offset: 11)));
    await tester.pump();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(sent, ['שורה\nשתיים']);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
  });

  testWidgets('a new line from the on-screen keyboard stays a new line', (tester) async {
    final sent = <String>[];
    await _pump(tester, ComposerBar(onSend: sent.add));
    await tester.enterText(find.byType(TextField), 'א\nב');
    await tester.pump();
    expect(sent, isEmpty);
  });

  testWidgets('takeover bar hands the conversation over and back', (tester) async {
    var taken = false;
    var returned = false;
    await _pump(
      tester,
      Column(
        children: [
          TakeoverBar.botActive(onTakeover: () => taken = true),
          TakeoverBar.youReply(onReturnToBot: () => returned = true),
        ],
      ),
    );
    await tester.tap(find.text('קחו את השיחה'));
    await tester.tap(find.text('החזרה לבוט'));
    expect(taken, isTrue);
    expect(returned, isTrue);
  });

  testWidgets('appointment card shows the badge of its status', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          AppointmentCard(time: '10:00 – 11:00', clientName: 'דנה לוי', service: 'קעקוע', status: AppointmentStatus.confirmed, deposit: 1250),
          AppointmentCard(time: '12:00 – 13:00', clientName: 'רון כהן', service: 'ייעוץ', status: AppointmentStatus.noShow),
        ],
      ),
    );
    expect(find.text('מאושר'), findsOneWidget);
    expect(find.text('לא הגיע'), findsOneWidget);
    expect(find.text('1,250'), findsOneWidget);
    expect(find.text('דל'), findsOneWidget); // initials come from the name
  });

  testWidgets('stage timeline lists every stage', (tester) async {
    await _pump(
      tester,
      const StageTimeline(
        steps: [
          TimelineStepData(label: 'פנייה', date: '02.11', state: TimelineState.done),
          TimelineStepData(label: 'תור נקבע', date: '12.11', state: TimelineState.current),
          TimelineStepData(label: 'הושלם', date: 'בהמשך', state: TimelineState.upcoming),
        ],
      ),
    );
    for (final t in ['פנייה', 'תור נקבע', 'הושלם']) {
      expect(find.text(t), findsOneWidget);
    }
  });

  testWidgets('stage stepper names every stage and checks the ones done', (tester) async {
    await _pump(tester, const StageStepper(labels: ['לפני שמתחילים', 'שהבוט יענה טוב יותר', 'לסיום'], current: 2));
    for (final t in ['לפני שמתחילים', 'שהבוט יענה טוב יותר', 'לסיום']) {
      expect(find.text(t), findsOneWidget);
    }
    expect(find.byGlyph(AppIcons.check), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('setup strip opens on tap, or closes from its own button', (tester) async {
    var opened = 0;
    var closed = 0;
    await _pump(
      tester,
      SetupStrip(title: 'הבוט עוד לא קובע תורים', detail: 'חסר בהגדרות: יומן גוגל', onTap: () => opened++, onClose: () => closed++),
    );
    expect(find.textContaining('חסר בהגדרות: יומן גוגל', findRichText: true), findsOneWidget);
    await tester.tap(find.byType(SetupStrip));
    expect(opened, 1);
    await tester.tap(find.byGlyph(AppIcons.close));
    expect(closed, 1);
  });

  testWidgets('menu button opens, runs the chosen entry and closes', (tester) async {
    String? chosen;
    await _pump(
      tester,
      AppMenuButton(
        entries: [
          AppMenuEntry(label: 'עריכה', onSelected: () => chosen = 'edit'),
          AppMenuEntry(label: 'מחיקה', danger: true, onSelected: () => chosen = 'delete'),
        ],
        builder: (context, toggle) => AppButton(label: 'פעולות', onPressed: toggle),
      ),
    );
    await tester.tap(find.text('פעולות'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('עריכה'), findsOneWidget);
    await tester.tap(find.text('מחיקה'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(chosen, 'delete');
    expect(find.text('עריכה'), findsNothing);
  });

  testWidgets('amount presets report the tapped sum', (tester) async {
    int? picked;
    await _pump(tester, AmountPresets(values: const [100, 200, 300], selected: 200, onSelected: (v) => picked = v));
    await tester.tap(find.text('300'));
    expect(picked, 300);
  });

  testWidgets('taken slots cannot be selected', (tester) async {
    String? picked;
    await _pump(
      tester,
      AppSlotGrid(
        slots: const [AppSlot('09:00'), AppSlot('09:30', taken: true)],
        selected: null,
        onSelected: (s) => picked = s,
      ),
    );
    await tester.tap(find.text('09:30'));
    expect(picked, isNull);
    await tester.tap(find.text('09:00'));
    expect(picked, '09:00');
  });

  testWidgets('the loader brings its own Material, the badge as the opening video ends, words under it', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // No Scaffold around it, as on the splash route: this used to render black with yellow-underlined text.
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
        home: const AppLoader(),
      ),
    );
    await tester.pump();

    final title = find.text('טוענים את הסטודיו');
    final material = find.ancestor(of: title, matching: find.byType(Material));
    expect(material, findsOneWidget);
    final ground = find.ancestor(of: title, matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppTheme.light.scaffoldBackgroundColor));
    expect(ground, findsOneWidget);
    expect(DefaultTextStyle.of(tester.element(title)).style.decoration, isNot(TextDecoration.underline));
    final mark = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'INK MIND TATTOO');
    expect(tester.getCenter(mark), const Offset(195, 422));
    final cover = math.max(390 / AppLoader.videoSize.width, 844 / AppLoader.videoSize.height);
    expect(tester.getSize(mark).width, moreOrLessEquals(AppLoader.badgeSize.width * cover * AppLoader.videoEndScale, epsilon: 0.01));
    expect(tester.getTopLeft(title).dy, greaterThan(tester.getBottomLeft(mark).dy));
    expect(find.byType(InkSquiggle), findsOneWidget);
  });

  testWidgets('after the opening video the badge keeps the size and place the video ends on', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget loader(bool entered) => MaterialApp(theme: AppTheme.light, home: AppLoader(fromVideo: true, entered: entered));
    final mark = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'INK MIND TATTOO');
    final cover = math.max(390 / AppLoader.videoSize.width, 844 / AppLoader.videoSize.height);
    final videoEnd = AppLoader.badgeSize.width * cover * AppLoader.videoEndScale;
    await tester.pumpWidget(loader(false));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getSize(mark).width, moreOrLessEquals(videoEnd, epsilon: 0.01));
    await tester.pumpWidget(loader(true));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.getSize(mark).width, moreOrLessEquals(videoEnd, epsilon: 0.01));
    expect(tester.getCenter(mark), const Offset(195, 422));
  });

  testWidgets('on a tablet, where no video plays, the badge stays modest; on a computer it is as its own video ends', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final mark = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'INK MIND TATTOO');
    for (final (size, width) in [
      (const Size(900, 1200), AppLoader.badgeWidth),
      (const Size(1440, 900), AppLoader.badgeSize.width * 0.9 * AppLoader.wideEndScale),
      (const Size(1366, 650), AppLoader.badgeSize.width * 1366 / 1600 * AppLoader.wideEndScale),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.light, home: const AppLoader()));
      await tester.pump();
      expect(tester.getSize(mark).width, moreOrLessEquals(width, epsilon: 0.01), reason: '$size');
      expect(tester.getCenter(mark), size.center(Offset.zero));
      expect(tester.getBottomLeft(find.byType(InkSquiggle)).dy, lessThanOrEqualTo(size.height), reason: '$size');
    }
  });

  testWidgets('the code field fills one box per digit, ignores non-digits and reports the full code once', (tester) async {
    final completed = <String>[];
    final controller = TextEditingController();
    await _pump(tester, AppCodeField(label: 'קוד אימות', controller: controller, onCompleted: completed.add));
    final input = find.descendant(of: find.byType(AppCodeField), matching: find.byType(EditableText));

    await tester.enterText(input, '04a2');
    await tester.pump();
    expect(controller.text, '042');
    for (final digit in ['0', '4', '2']) {
      expect(find.text(digit), findsOneWidget, reason: digit);
    }
    expect(completed, isEmpty);

    await tester.enterText(input, '042917');
    await tester.pump();
    expect(completed, ['042917']);

    await tester.enterText(input, '0429171234');
    await tester.pump();
    expect(controller.text, '042917', reason: 'longer input is cut at six digits');
  });

  testWidgets('the code field shows its error under the boxes', (tester) async {
    await _pump(tester, const AppCodeField(errorText: 'הקוד שגוי'));
    expect(find.text('הקוד שגוי'), findsOneWidget);
  });

  testWidgets('logo mark paints without errors', (tester) async {
    await _pump(tester, const Column(children: [LogoMark(height: 48), BrandLockup(), AppLoader()]));
    expect(tester.takeException(), isNull);
  });
}
