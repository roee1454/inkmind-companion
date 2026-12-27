import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/logic/calendar_format.dart';
import 'package:companion/features/calendar/modals/calendar_sheets.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/features/calendar/widgets/calendar_week_grid.dart';
import 'package:companion/features/customers/state/customers_state.dart' show blacklistProvider;
import 'package:companion/features/projects/state/projects_state.dart' show projectBoardProvider;
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'calendar_test.dart' show container, pumpCalendar, settle;

// Sunday 6 December 2026.
final _sunday = DateTime(2026, 12, 6);

const _maya = CalStaff(id: 's1', name: 'מאיה לוי', workHours: []), _dan = CalStaff(id: 's2', name: 'דן כהן', workHours: []);

Appointment _appt(String id, int day, int hour, {String? staff = 's1', String? staffName = 'מאיה לוי', ApptStatus status = ApptStatus.confirmed}) => Appointment(
  id: id,
  customerId: 'c-$id',
  staffId: staff,
  staffName: staffName,
  clientName: 'לקוח $id',
  clientPhone: null,
  start: _sunday.add(Duration(days: day, hours: hour)),
  minutes: 60,
  kind: ApptKind.session,
  status: status,
);

CalendarData _data(List<Appointment> appointments, {List<Closure> closures = const [], List<CalStaff> staff = const [_maya, _dan]}) =>
    CalendarData(appointments: appointments, blocks: const [], closures: closures, staff: staff);

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final c = container();
  addTearDown(c.dispose);
  // The grids read the projects' names and the blacklist: load them outside the test's fake clock.
  await tester.runAsync(() => Future.wait([c.read(projectBoardProvider.future), c.read(blacklistProvider.future)]));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
  await settle(tester);
}

CalGridActions _actions({CalMove? onMove}) => CalGridActions(onAppt: (_) {}, onBlock: (_) {}, onMove: onMove);

Widget _board(CalendarData data, {bool withOff = false, CalMove? onMove, void Function(DateTime day, String? staffId)? onNew}) => CalWeekBoard(
  data: data,
  weekOf: _sunday,
  now: _sunday,
  withOff: withOff,
  actions: _actions(onMove: onMove),
  onDay: (_) {},
  onNew: onNew ?? (_, _) {},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the week board: an exception on a closed day and on Saturday shows, and nothing is lost without an artist', (tester) async {
    await _pump(
      tester,
      _board(
        _data(
          [
            _appt('a', 2, 12),
            _appt('b', 6, 12),
            _appt('c', 1, 12, staff: null, staffName: null),
            _appt('d', 1, 14, staff: 'gone', staffName: 'נועה שעזבה'),
          ],
          closures: [Closure(id: 'x', day: addDays(_sunday, 2), reason: 'חנוכה')],
        ),
      ),
    );
    for (final id in ['a', 'b', 'c', 'd']) {
      expect(find.text('לקוח $id'), findsOneWidget, reason: id);
    }
    expect(find.text('ללא אמן'), findsOneWidget);
    expect(find.text('נועה שעזבה'), findsOneWidget);
  });

  testWidgets('the week board leaves out what was cancelled until the filter asks for it', (tester) async {
    final data = _data([_appt('a', 1, 12, status: ApptStatus.cancelled), _appt('b', 1, 14)]);
    await _pump(tester, _board(data));
    expect(find.text('לקוח a'), findsNothing);
    await _pump(tester, _board(data, withOff: true));
    expect(find.text('לקוח a'), findsOneWidget);
  });

  testWidgets('dragging an appointment on the week board asks for the new day and artist, at the same hour', (tester) async {
    (String, DateTime, int, String?)? moved;
    await _pump(
      tester,
      _board(_data([_appt('a', 1, 12), _appt('b', 3, 12, staff: 's2', staffName: 'דן כהן')]), onMove: (a, day, minutes, staff) => moved = (a.id, day, minutes, staff)),
    );
    final from = tester.getCenter(find.text('לקוח a')), to = tester.getCenter(find.text('לקוח b'));
    final drag = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
    for (var i = 1; i <= 10; i++) {
      await drag.moveTo(Offset.lerp(from, to, i / 10)!);
      await tester.pump();
    }
    expect(find.textContaining('רביעי 9.12 · דן'), findsOneWidget, reason: 'where it would land');
    await drag.up();
    await settle(tester);
    expect(moved, ('a', addDays(_sunday, 3), 12 * 60, 's2'));
  });

  testWidgets('empty room on the week board books that artist on that day, not on a closed one', (tester) async {
    final booked = <(DateTime, String?)>[];
    await _pump(tester, _board(_data([_appt('a', 1, 12), _appt('s', 6, 12)]), onNew: (day, staff) => booked.add((day, staff))));
    final row = tester.getCenter(find.text('דן')).dy;
    await tester.tapAt(Offset(tester.getCenter(find.text('לקוח a')).dx, row));
    expect(booked, [(addDays(_sunday, 1), 's2')]);
    await tester.tapAt(Offset(tester.getCenter(find.text('לקוח s')).dx, row));
    expect(booked, hasLength(1));
  });

  testWidgets('the day: a former artist and a closed day keep their appointments', (tester) async {
    final data = _data(
      [_appt('a', 2, 12), _appt('d', 2, 14, staff: 'gone', staffName: 'נועה שעזבה')],
      closures: [Closure(id: 'x', day: addDays(_sunday, 2), reason: 'חנוכה')],
    );
    await _pump(tester, CalDayGrid(data: data, day: addDays(_sunday, 2), now: _sunday, actions: _actions(), onNew: (_) {}));
    expect(find.text('לקוח a'), findsOneWidget);
    expect(find.text('לקוח d'), findsOneWidget);
    expect(find.text('נועה שעזבה'), findsOneWidget);
    expect(CalDayGrid.count(data, addDays(_sunday, 2)), 2);
  });

  test('two artists with one first name go by their whole names', () {
    final data = _data(const [], staff: const [_maya, _dan, CalStaff(id: 's3', name: 'מאיה בר', workHours: [])]);
    expect([for (final s in data.staff) data.shortName(s)], ['מאיה לוי', 'דן', 'מאיה בר']);
  });

  testWidgets('typing a final price keeps the cursor in the field', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    final data = c.read(calendarDataProvider).value!;
    final a = data.appointments.firstWhere((a) => a.status == ApptStatus.confirmed && a.kind.billable);
    await _pumpSheet(tester, c, CloseSessionSheet(id: a.id));
    // The sheet reads the project's money from a mock that was loaded outside the test's fake clock: let that clock run too.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settle(tester);
    final field = find.descendant(of: find.byType(AppAmountField), matching: find.byType(EditableText));
    await tester.tap(field);
    await settle(tester);
    await tester.enterText(field, '9');
    await settle(tester);
    expect(tester.widget<EditableText>(field).focusNode.hasFocus, isTrue);
    expect(tester.widget<EditableText>(field).controller.text, '9');
  });
}

Future<void> _pumpSheet(WidgetTester tester, ProviderContainer c, Widget sheet) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: AppTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: sheet),
        ),
      ),
    ),
  );
  await settle(tester);
}
