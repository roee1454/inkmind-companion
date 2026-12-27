import 'package:companion/features/calendar/data/calendar_models.dart';
import 'package:companion/features/calendar/state/calendar_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'calendar_test.dart' show container, pumpCalendar, settle;

/// A phone shows what was booked on a closed day on purpose, as a computer does.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Days of this month: another month would load the calendar again, over the data of the test.
  final now = DateTime.now();
  DateTime first(int weekday) => [for (var d = 1; d <= 7; d++) DateTime(now.year, now.month, d)].firstWhere((d) => d.weekday == weekday);
  final saturday = first(DateTime.saturday);
  final tuesday = first(DateTime.tuesday);
  Appointment booked(String name, DateTime day) => Appointment(
    id: name,
    customerId: 'c-$name',
    staffId: null,
    staffName: null,
    clientName: name,
    clientPhone: null,
    start: day.add(const Duration(hours: 12)),
    minutes: 60,
    kind: ApptKind.session,
    status: ApptStatus.confirmed,
  );

  Future<ProviderContainer> open(WidgetTester tester, {required List<Appointment> appointments}) async {
    final c = container();
    await pumpCalendar(tester, c);
    final calendar = c.read(calendarDataProvider.notifier);
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    calendar.state = AsyncData(
      c.read(calendarDataProvider).value!.copyWith(appointments: appointments, blocks: const [], closures: [Closure(id: 'x', day: tuesday, reason: 'חנוכה')]),
    );
    return c;
  }

  testWidgets('the day and the month show it, with the reason of the closure', (tester) async {
    final c = await open(tester, appointments: [booked('דנה', saturday), booked('יעל', tuesday)]);
    for (final (day, name, reason) in [(saturday, 'דנה', 'הסטודיו סגור בשבת'), (tuesday, 'יעל', 'חנוכה')]) {
      c.read(calendarFocusProvider.notifier).openDay(day);
      await settle(tester);
      expect(find.textContaining(name), findsWidgets, reason: 'day: $name');
      expect(find.textContaining(reason), findsWidgets, reason: 'day: $reason');
      c.read(calendarFocusProvider.notifier).setView(CalendarView.month);
      await settle(tester);
      expect(find.textContaining(name, skipOffstage: false), findsWidgets, reason: 'month: $name');
    }
  });

  testWidgets('a closed day with nothing booked says it is closed', (tester) async {
    final c = await open(tester, appointments: const []);
    c.read(calendarFocusProvider.notifier).openDay(saturday);
    await settle(tester);
    expect(find.text('הסטודיו סגור בשבת'), findsOneWidget);
    c.read(calendarFocusProvider.notifier).openDay(tuesday);
    await settle(tester);
    expect(find.text('הסטודיו סגור ביום הזה'), findsOneWidget);
  });
}
