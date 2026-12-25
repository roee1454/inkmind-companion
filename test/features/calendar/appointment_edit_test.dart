import 'package:companion/features/calendar/data/calendar_repository.dart';
import 'package:companion/features/calendar/modals/appointment_edit_sheet.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';

import '../projects/projects_support.dart';
import 'calendar_test.dart' show container, pumpCalendar, settle;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only what is sent changes, and a price is cleared with null', () async {
    final calendar = CalendarRepository(mockApiClient().api);
    final before = await calendar.appointment('pa-24');
    final longer = await calendar.edit('pa-24', {'durationMinutes': 300, 'priceMin': 1800, 'priceMax': 2200, 'tattooDescription': 'גדול יותר, 20 ס״מ'});
    expect((longer.minutes, longer.priceMin, longer.priceMax, longer.style), (300, 1800, 2200, 'גדול יותר, 20 ס״מ'));
    expect(longer.start, before.start);
    final cleared = await calendar.edit('pa-24', {'priceMin': null, 'priceMax': null});
    expect((cleared.minutes, cleared.priceMin, cleared.priceMax), (300, null, null));
  });

  testWidgets('from the details: another length and description are saved, and the hour stays', (tester) async {
    final c = container();
    await pumpCalendar(tester, c);
    final data = c.read(calendarDataProvider).value!;
    // (One with a deposit is left out: its badge is too wide in the test font.)
    final a = data.appointments.firstWhere(
      (a) => a.isOpen && a.kind.billable && a.deposit == null && a.minutes > 60 && data.appointmentsOn(a.day).where((o) => o.clientName == a.clientName).length == 1,
    );
    c.read(calendarFocusProvider.notifier).openDay(a.day);
    await settle(tester);
    await tester.ensureVisible(find.text(a.clientName, skipOffstage: false).first);
    await settle(tester);
    await tester.tap(find.text(a.clientName).first);
    await settle(tester);
    await tester.ensureVisible(find.text('עריכת פרטי התור', skipOffstage: false));
    await settle(tester);
    await tester.tap(find.text('עריכת פרטי התור'));
    await settle(tester);
    final sheet = find.byType(EditAppointmentSheet);
    Finder inSheet(Finder what) => find.descendant(of: sheet, matching: what);
    await tester.tap(inSheet(find.text('שעה')));
    await tester.enterText(inSheet(find.descendant(of: find.byType(AppTextArea), matching: find.byType(EditableText))), 'סקיצה חדשה');
    await settle(tester);
    await tester.tap(inSheet(find.text('שמירה')));
    // The mock reads its files on real timers and answers on the fake clock: alternate.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester);
    expect(sheet, findsNothing);
    final after = c.read(calendarDataProvider).value!.appointments.firstWhere((x) => x.id == a.id);
    expect((after.minutes, after.style, after.start), (60, 'סקיצה חדשה', a.start));
  });
}
