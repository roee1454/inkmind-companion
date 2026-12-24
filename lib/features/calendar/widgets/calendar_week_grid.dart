import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../customers/state/customers_state.dart' show blacklistProvider;
import '../../projects/state/projects_state.dart' show projectTitlesProvider;
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';

/// An appointment dropped somewhere else on a grid: its new day and start (minutes from midnight), and its new artist when
/// it moved to another artist.
typedef CalMove = void Function(Appointment a, DateTime day, int minutes, String? staffId);

/// What the computer's grids do with what is on them.
class CalGridActions {
  const CalGridActions({required this.onAppt, required this.onBlock, this.onMove, this.menuFor});

  final ValueChanged<Appointment> onAppt;
  final ValueChanged<TimeBlock> onBlock;

  /// An open appointment dragged to another time, day or artist (a null artist: the same one). The caller confirms it.
  final CalMove? onMove;

  /// What a right click on an appointment offers.
  final List<AppMenuEntry> Function(Appointment a)? menuFor;
}

/// A person the grids give a row or a column to.
class _Person {
  const _Person({required this.id, required this.name, this.staff, this.known = true});

  /// Null for the appointments that have no artist.
  final String? id;
  final String name;

  /// Null for someone who is no longer in the team.
  final CalStaff? staff;

  /// Whether [name] is a person's.
  final bool known;

  String get initials => known ? initialsOf(staff?.name ?? name) : '';

  bool has(AgendaEntry e) => (e.appt != null ? e.appt!.staffId : e.block!.staffId) == id;
}

/// The studio's artists (or the chosen one), and after them whoever else [entries] belong to: an artist who left the team,
/// and "ללא אמן".
List<_Person> _people(CalendarData data, Iterable<AgendaEntry> entries, String? staffId) {
  final team = [
    for (final s in staffId == null ? data.staff : [?data.staffById(staffId)]) _Person(id: s.id, name: data.shortName(s), staff: s),
  ];
  final others = <String, String?>{};
  var none = false;
  for (final e in entries) {
    final id = e.appt != null ? e.appt!.staffId : e.block!.staffId;
    if (id == null) {
      none = true;
    } else if (team.every((p) => p.id != id)) {
      others[id] = e.appt?.staffName ?? e.block?.staffName ?? others[id];
    }
  }
  return [...team, for (final o in others.entries) _Person(id: o.key, name: o.value ?? 'לא בצוות', known: o.value != null), if (none) const _Person(id: null, name: 'ללא אמן', known: false)];
}

/// What the grids show of a day: every appointment but the ones that will not take place, unless the filter asks for those
/// ([withOff]). On a day the studio is closed only what was booked there on purpose.
List<AgendaEntry> _entriesOn(CalendarData data, DateTime d, {String? staffId, required bool withOff}) {
  final closed = data.isClosed(d);
  return [
    for (final e in data.agendaOn(d, staffId: staffId))
      if (e.appt == null ? !closed : withOff || CalWeekGrid.shown(e.appt!)) e,
  ];
}

int _count(Iterable<AgendaEntry> entries) => entries.where((e) => e.appt != null).length;

/// Turns the day's entries into the blocks the grids draw.
class _Events {
  _Events(WidgetRef ref, this.actions) : titles = ref.watch(projectTitlesProvider), marked = ref.watch(blacklistProvider).value ?? const {};

  final CalGridActions actions;
  final Map<String, String> titles;
  final Map<String, Object?> marked;

  TimeGridEvent of(AgendaEntry e, {bool artist = false, void Function(int column, int start)? onMove, void Function(int row, int day)? onPlace}) {
    final a = e.appt;
    if (a == null) {
      final b = e.block!;
      return TimeGridEvent(
        start: e.startMinutes,
        end: e.endMinutes,
        title: b.reason,
        blocked: true,
        tooltip: [b.reason, [b.wordsRange, if (artist) ?b.staffName].join(' · ')].join('\n'),
        onTap: () => actions.onBlock(b),
      );
    }
    final project = a.projectLine(titles[a.projectId]);
    final pending = a.status == ApptStatus.pending;
    final off = !CalWeekGrid.shown(a);
    final movable = actions.onMove != null && a.isOpen;
    return TimeGridEvent(
      start: e.startMinutes,
      end: e.endMinutes,
      title: a.forWhom,
      subtitle: project,
      colorKey: a.staffId,
      tentative: pending,
      off: off,
      warning: marked.containsKey(a.customerId),
      tooltip: [
        a.forWhom,
        [a.wordsRange, if (artist) a.artist].join(' · '),
        ?project,
        if (pending) 'ממתין לאישור',
        if (off) a.status.label,
        if (marked.containsKey(a.customerId)) 'לקוח מושחר',
      ].join('\n'),
      onTap: () => actions.onAppt(a),
      onMove: movable ? onMove : null,
      onPlace: movable ? onPlace : null,
      menu: actions.menuFor?.call(a) ?? const [],
    );
  }
}

/// The head of a day in a week, and its shading.
TimeGridColumn _dayColumn(
  CalendarData data,
  DateTime d, {
  required DateTime today,
  required List<AgendaEntry> entries,
  List<TimeGridEvent> events = const [],
  String? off,
  required ValueChanged<DateTime> onDay,
  ValueChanged<DateTime>? onNew,
}) {
  final closure = data.closureOn(d);
  final count = _count(entries);
  final closed = data.isClosed(d);
  return TimeGridColumn(
    title: weekdayName(d),
    subtitle: '${d.day}.${d.month}',
    highlighted: sameDay(d, today),
    closedLabel: closure?.reason ?? (closed ? 'סגור' : off),
    closedDetail: closure == null ? null : 'הסטודיו סגור',
    slim: isSaturday(d) && entries.isEmpty,
    note: closed && count == 0 ? null : apptCount(count),
    events: events,
    onHeaderTap: () => onDay(d),
    onEmptyTap: closed || onNew == null ? null : () => onNew(d),
  );
}

/// The week of the whole studio, for computers: a row per artist and a column per day, Sunday at the start edge (right).
/// Appointments stand in their artist's colour (dashed while they wait for approval), time blocks in grey; a day an artist
/// does not work and a closed day are shaded. Cancelled appointments and no-shows are left out unless the filter asks for them.
class CalWeekBoard extends ConsumerWidget {
  const CalWeekBoard({
    super.key,
    required this.data,
    required this.weekOf,
    required this.now,
    this.withOff = false,
    required this.actions,
    required this.onDay,
    required this.onNew,
  });

  final CalendarData data;
  final DateTime weekOf;
  final DateTime now;
  final bool withOff;
  final CalGridActions actions;

  /// The day's header, and its "more": open that day.
  final ValueChanged<DateTime> onDay;

  /// Empty room in an artist's day: book there.
  final void Function(DateTime day, String? staffId) onNew;

  /// Whether the week has more than one person to show: with one, [CalWeekGrid] gives them the hours instead.
  static bool fits(CalendarData data, DateTime weekOf, {bool withOff = false}) =>
      _people(data, [for (var i = 0; i < 7; i++) ..._entriesOn(data, addDays(weekStart(weekOf), i), withOff: withOff)], null).length > 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final make = _Events(ref, actions);
    final start = weekStart(weekOf);
    final dates = [for (var i = 0; i < 7; i++) addDays(start, i)];
    final entries = [for (final d in dates) _entriesOn(data, d, withOff: withOff)];
    final people = _people(data, entries.expand((e) => e), null);

    TimeGridEvent event(AgendaEntry e) => make.of(
      e,
      artist: true,
      onPlace: (row, day) {
        final a = e.appt!, to = people[row];
        // Only a row of the team takes an appointment over; dropped on another it moves to that day with its own artist.
        actions.onMove!(a, dates[day], a.startMinutes, to.staff == null ? null : to.id);
      },
    );

    return WeekBoard(
      legend: 'ממתין לאישור',
      days: [for (final (i, d) in dates.indexed) _dayColumn(data, d, today: dateOnly(now), entries: entries[i], onDay: onDay)],
      rows: [
        for (final p in people)
          WeekBoardRow(
            name: p.name,
            initials: p.initials,
            colorKey: p.id,
            cells: [
              for (final (i, d) in dates.indexed)
                WeekBoardCell(
                  events: [for (final e in entries[i]) if (p.has(e)) event(e)],
                  offLabel: p.staff != null && !data.isClosed(d) && p.staff!.hoursOn(d) == null ? 'לא עובד' : null,
                  onTap: data.isClosed(d) ? null : () => onNew(d, p.staff?.id),
                ),
            ],
          ),
      ],
    );
  }
}

/// The week of one artist on an hour grid, for computers: a column per day, each appointment placed by its time, and a line
/// at the current time.
class CalWeekGrid extends ConsumerWidget {
  const CalWeekGrid({
    super.key,
    required this.data,
    required this.weekOf,
    required this.now,
    this.staffId,
    this.withOff = false,
    required this.actions,
    required this.onDay,
    required this.onNew,
  });

  final CalendarData data;
  final DateTime weekOf;
  final DateTime now;
  final String? staffId;

  /// Show what will not take place too: the filter asks for it.
  final bool withOff;
  final CalGridActions actions;

  /// The day's header: open that day.
  final ValueChanged<DateTime> onDay;

  /// Empty time in a day: book there.
  final ValueChanged<DateTime> onNew;

  static bool shown(Appointment a) => a.status != ApptStatus.cancelled && a.status != ApptStatus.noShow;

  /// The hours a grid of [days] spans: the working hours of the artists shown, stretched to fit every entry, 10:00-19:00 at
  /// least.
  static (int, int) hourRange(CalendarData data, Iterable<DateTime> days, {String? staffId, bool withOff = false}) {
    var from = 10 * 60, to = 19 * 60;
    final staff = staffId == null ? data.staff : [?data.staffById(staffId)];
    for (final d in days) {
      for (final s in staff) {
        final h = s.hoursOn(d);
        if (h == null || data.isClosed(d)) continue;
        from = math.min(from, h.$1);
        to = math.max(to, h.$2);
      }
      for (final e in _entriesOn(data, d, staffId: staffId, withOff: withOff)) {
        from = math.min(from, e.startMinutes);
        to = math.max(to, e.endMinutes);
      }
    }
    return (from ~/ 60, math.min(24, (to + 59) ~/ 60));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final make = _Events(ref, actions);
    final start = weekStart(weekOf);
    final dates = [for (var i = 0; i < 7; i++) addDays(start, i)];
    final (fromHour, toHour) = hourRange(data, dates, staffId: staffId, withOff: withOff);
    final person = data.staffById(staffId) ?? (data.staff.length == 1 ? data.staff.first : null);
    final today = dates.indexWhere((d) => sameDay(d, now));
    return TimeGrid(
      columns: [
        for (final d in dates)
          () {
            final entries = _entriesOn(data, d, staffId: staffId, withOff: withOff);
            return _dayColumn(
              data,
              d,
              today: dateOnly(now),
              entries: entries,
              events: [
                for (final e in entries) make.of(e, onMove: (column, start) => actions.onMove!(e.appt!, dates[column], start, null)),
              ],
              off: person != null && person.hoursOn(d) == null && entries.isEmpty ? 'לא עובד' : null,
              onDay: onDay,
              onNew: onNew,
            );
          }(),
      ],
      startHour: fromHour,
      endHour: toHour,
      now: today < 0 ? null : (column: today, minutes: now.hour * 60 + now.minute),
    );
  }
}

/// One day on an hour grid, for computers: a column per artist (only the chosen one when the calendar is filtered to an
/// artist), each with that artist's appointments and time blocks and their working hours in the header; an artist who
/// does not work that day has the column shaded. Appointments with no artist get a column of their own.
class CalDayGrid extends ConsumerWidget {
  const CalDayGrid({
    super.key,
    required this.data,
    required this.day,
    required this.now,
    this.staffId,
    this.withOff = false,
    required this.actions,
    required this.onNew,
  });

  final CalendarData data;
  final DateTime day;
  final DateTime now;
  final String? staffId;
  final bool withOff;
  final CalGridActions actions;

  /// Empty time in an artist's column: book with that artist.
  final ValueChanged<String?> onNew;

  /// How many appointments the day shows.
  static int count(CalendarData data, DateTime day, {String? staffId, bool withOff = false}) =>
      _count(_entriesOn(data, day, staffId: staffId, withOff: withOff));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final make = _Events(ref, actions);
    final closed = data.isClosed(day);
    final entries = _entriesOn(data, day, staffId: staffId, withOff: withOff);
    final people = _people(data, entries, staffId);
    final (fromHour, toHour) = CalWeekGrid.hourRange(data, [day], staffId: staffId, withOff: withOff);
    return TimeGrid(
      columns: [
        for (final p in people)
          () {
            final own = [for (final e in entries) if (p.has(e)) e];
            final count = _count(own);
            final hours = closed ? null : p.staff?.hoursOn(day);
            return TimeGridColumn(
              title: p.name,
              subtitle: p.staff == null || closed
                  ? ''
                  : hours == null
                  ? 'לא עובד'
                  : '${minutesToHhmm(hours.$1)} עד ${minutesToHhmm(hours.$2)}',
              initials: p.initials,
              colorKey: p.id,
              note: count == 0 ? null : apptCount(count),
              closedLabel: closed ? (data.closureOn(day)?.reason ?? 'סגור') : (p.staff != null && hours == null ? 'לא עובד היום' : null),
              events: [
                for (final e in own)
                  // A column is an artist: dropped in another one, the appointment moves to that artist.
                  make.of(e, onMove: (column, start) => actions.onMove!(e.appt!, day, start, people[column].staff?.id)),
              ],
              onEmptyTap: closed ? null : () => onNew(p.staff?.id),
            );
          }(),
      ],
      startHour: fromHour,
      endHour: toHour,
      now: sameDay(day, now) ? (column: -1, minutes: now.hour * 60 + now.minute) : null,
    );
  }
}

/// The month on a computer: a row per week, and in each day its appointments and time blocks as one-line rows (start time
/// and customer) in the artist's colour. The days around the month that fill its first and last weeks are shown too,
/// quieter.
class CalMonthBoard extends ConsumerWidget {
  const CalMonthBoard({
    super.key,
    required this.data,
    required this.month,
    required this.now,
    this.staffId,
    this.withOff = false,
    required this.actions,
    required this.onDay,
  });

  final CalendarData data;

  /// Any day of the month shown.
  final DateTime month;
  final DateTime now;
  final String? staffId;
  final bool withOff;
  final CalGridActions actions;

  /// A click on a day, or on its "more": open that day.
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final make = _Events(ref, actions);
    final start = weekStart(DateTime(month.year, month.month));
    final end = addDays(weekStart(DateTime(month.year, month.month + 1, 0)), 7);
    return MonthGrid(
      weekdays: [for (var i = 0; i < 7; i++) weekdayName(addDays(start, i))],
      days: [
        for (var d = start; d.isBefore(end); d = addDays(d, 1))
          MonthGridDay(
            date: d,
            inMonth: d.month == month.month,
            today: sameDay(d, now),
            closedLabel: data.closureOn(d)?.reason ?? (isSaturday(d) ? 'סגור' : null),
            events: [for (final e in _entriesOn(data, d, staffId: staffId, withOff: withOff)) make.of(e, artist: true)],
            onTap: () => onDay(d),
          ),
      ],
    );
  }
}
