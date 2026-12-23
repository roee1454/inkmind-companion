import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../customers/state/customers_state.dart' show blacklistProvider;
import '../../projects/state/projects_state.dart' show projectTitlesProvider;
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';

/// An appointment dropped somewhere else on a grid: its new day and start (minutes from midnight), and its new artist when
/// it moved to another artist's column.
typedef CalMove = void Function(Appointment a, DateTime day, int minutes, String? staffId);

/// The week on an hour grid, for computers: Sunday at the start edge (right), a column per day, each appointment placed by
/// its time in its artist's colour (dashed while it waits for approval), time blocks in grey, closed days shaded and a line
/// at the current time. Cancelled appointments and no-shows are left out.
class CalWeekGrid extends ConsumerWidget {
  const CalWeekGrid({
    super.key,
    required this.data,
    required this.weekOf,
    required this.now,
    this.staffId,
    required this.onAppt,
    required this.onBlock,
    required this.onDay,
    required this.onNew,
    this.onMove,
    this.menuFor,
  });

  final CalendarData data;
  final DateTime weekOf;
  final DateTime now;
  final String? staffId;
  final ValueChanged<Appointment> onAppt;
  final ValueChanged<TimeBlock> onBlock;

  /// The day's header: open that day.
  final ValueChanged<DateTime> onDay;

  /// Empty time in a day: book there.
  final ValueChanged<DateTime> onNew;

  /// An open appointment dragged to another day or time ([staffId] is null: same artist). The caller confirms it.
  final CalMove? onMove;

  /// What a right click on an appointment offers.
  final List<AppMenuEntry> Function(Appointment a)? menuFor;

  static bool shown(Appointment a) => a.status != ApptStatus.cancelled && a.status != ApptStatus.noShow;

  /// The hours the grid spans: the working hours of the artists shown, stretched to fit every entry, 10:00-19:00 at least.
  static (int, int) hourRange(CalendarData data, DateTime weekOf, {String? staffId}) {
    var from = 10 * 60, to = 19 * 60;
    final start = weekStart(weekOf);
    final staff = staffId == null ? data.staff : [?data.staffById(staffId)];
    for (var i = 0; i < 7; i++) {
      final d = addDays(start, i);
      for (final s in staff) {
        final h = s.hoursOn(d);
        if (h == null) continue;
        from = math.min(from, h.$1);
        to = math.max(to, h.$2);
      }
      for (final e in data.agendaOn(d, staffId: staffId)) {
        if (e.appt != null && !shown(e.appt!)) continue;
        from = math.min(from, e.startMinutes);
        to = math.max(to, e.endMinutes);
      }
    }
    return (from ~/ 60, math.min(24, (to + 59) ~/ 60));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titles = ref.watch(projectTitlesProvider);
    final marked = ref.watch(blacklistProvider).value ?? const {};
    final start = weekStart(weekOf);
    final (fromHour, toHour) = hourRange(data, weekOf, staffId: staffId);
    final today = dateOnly(now);
    int? nowColumn;
    final columns = <TimeGridColumn>[];
    for (var i = 0; i < 7; i++) {
      final d = addDays(start, i);
      if (sameDay(d, today)) nowColumn = i;
      final closure = data.closureOn(d);
      final entries = closure == null && !isSaturday(d) ? data.agendaOn(d, staffId: staffId) : const <AgendaEntry>[];
      final events = <TimeGridEvent>[];
      for (final e in entries) {
        final a = e.appt;
        if (a != null) {
          if (!shown(a)) continue;
          final project = a.projectLine(titles[a.projectId]);
          events.add(
            TimeGridEvent(
              start: e.startMinutes,
              end: e.endMinutes,
              title: a.forWhom,
              subtitle: '${a.plainRange} · ${a.artist}',
              colorKey: a.staffId,
              tentative: a.status == ApptStatus.pending,
              warning: marked.containsKey(a.customerId),
              tooltip: [
                a.forWhom,
                '${a.plainRange} · ${a.artist}',
                ?project,
                if (a.status == ApptStatus.pending) 'ממתין לאישור',
                if (marked.containsKey(a.customerId)) 'לקוח מושחר',
              ].join('\n'),
              onTap: () => onAppt(a),
              onMove: onMove == null || !a.isOpen ? null : (column, start) => onMove!(a, addDays(weekStart(weekOf), column), start, null),
              menu: menuFor?.call(a) ?? const [],
            ),
          );
        } else {
          final b = e.block!;
          events.add(
            TimeGridEvent(
              start: e.startMinutes,
              end: e.endMinutes,
              title: b.reason,
              subtitle: '${b.plainRange}${b.staffName == null ? '' : ' · ${b.staffName}'}',
              blocked: true,
              onTap: () => onBlock(b),
            ),
          );
        }
      }
      final count = entries.where((e) => e.appt?.isOpen ?? false).length;
      columns.add(
        TimeGridColumn(
          title: weekdayName(d),
          subtitle: '${d.day}.${d.month}',
          highlighted: sameDay(d, today),
          closedLabel: closure?.reason ?? (isSaturday(d) ? 'סגור' : null),
          badge: count == 0 ? null : '$count',
          events: events,
          onHeaderTap: () => onDay(d),
          onEmptyTap: () => onNew(d),
        ),
      );
    }
    return TimeGrid(
      columns: columns,
      startHour: fromHour,
      endHour: toHour,
      now: nowColumn == null ? null : (column: nowColumn, minutes: now.hour * 60 + now.minute),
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
    required this.onAppt,
    required this.onBlock,
    required this.onNew,
    this.onMove,
    this.menuFor,
  });

  final CalendarData data;
  final DateTime day;
  final DateTime now;
  final String? staffId;
  final ValueChanged<Appointment> onAppt;
  final ValueChanged<TimeBlock> onBlock;

  /// Empty time in an artist's column: book with that artist.
  final ValueChanged<String?> onNew;

  /// An open appointment dragged to another time or another artist's column. The caller confirms it.
  final CalMove? onMove;

  /// What a right click on an appointment offers.
  final List<AppMenuEntry> Function(Appointment a)? menuFor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titles = ref.watch(projectTitlesProvider);
    final marked = ref.watch(blacklistProvider).value ?? const {};
    final closure = data.closureOn(day);
    final closed = closure != null || isSaturday(day);
    final entries = closed ? const <AgendaEntry>[] : data.agendaOn(day, staffId: staffId);
    final staff = staffId == null ? data.staff : [?data.staffById(staffId)];
    final unassigned = [for (final e in entries) if (e.appt != null && e.appt!.staffId == null && CalWeekGrid.shown(e.appt!)) e];

    TimeGridEvent event(AgendaEntry e) {
      final a = e.appt;
      if (a == null) {
        final b = e.block!;
        return TimeGridEvent(start: e.startMinutes, end: e.endMinutes, title: b.reason, subtitle: b.plainRange, blocked: true, onTap: () => onBlock(b));
      }
      final project = a.projectLine(titles[a.projectId]);
      return TimeGridEvent(
        start: e.startMinutes,
        end: e.endMinutes,
        title: a.forWhom,
        subtitle: project == null ? a.plainRange : '${a.plainRange} · $project',
        colorKey: a.staffId,
        tentative: a.status == ApptStatus.pending,
        warning: marked.containsKey(a.customerId),
        tooltip: [
          a.forWhom,
          a.plainRange,
          ?project,
          if (a.status == ApptStatus.pending) 'ממתין לאישור',
          if (marked.containsKey(a.customerId)) 'לקוח מושחר',
        ].join('\n'),
        onTap: () => onAppt(a),
        // A column is an artist: dropped in another one, the appointment moves to that artist ("ללא אמן" keeps its own).
        onMove: onMove == null || !a.isOpen ? null : (column, start) => onMove!(a, day, start, column < staff.length ? staff[column].id : null),
        menu: menuFor?.call(a) ?? const [],
      );
    }

    final columns = <TimeGridColumn>[
      for (final s in staff)
        () {
          final hours = s.hoursOn(day);
          final own = [
            for (final e in entries)
              if ((e.appt?.staffId ?? e.block?.staffId) == s.id && (e.appt == null || CalWeekGrid.shown(e.appt!))) e,
          ];
          final count = own.where((e) => e.appt?.isOpen ?? false).length;
          return TimeGridColumn(
            title: s.firstName,
            subtitle: hours == null ? 'לא עובד' : '\u2066${minutesToHhmm(hours.$1)}–${minutesToHhmm(hours.$2)}\u2069',
            badge: count == 0 ? null : '$count',
            closedLabel: closed ? (closure?.reason ?? 'סגור') : (hours == null && own.isEmpty ? 'לא עובד היום' : null),
            events: [for (final e in own) event(e)],
            onEmptyTap: () => onNew(s.id),
          );
        }(),
      if (unassigned.isNotEmpty)
        TimeGridColumn(title: 'ללא אמן', subtitle: '${unassigned.length}', events: [for (final e in unassigned) event(e)], onEmptyTap: () => onNew(null)),
    ];
    final (fromHour, toHour) = CalWeekGrid.hourRange(data, day, staffId: staffId);
    return TimeGrid(
      columns: columns,
      startHour: fromHour,
      endHour: toHour,
      now: sameDay(day, now) ? (column: -1, minutes: now.hour * 60 + now.minute) : null,
    );
  }
}

/// The month on a computer, in the frame of the week and day grids: a row per week, and in each day its appointments and
/// time blocks as one-line rows (start time and customer) in the artist's colour. The days around the month that fill
/// its first and last weeks are shown too, quieter. Cancelled appointments and no-shows are left out, as on the week.
class CalMonthBoard extends ConsumerWidget {
  const CalMonthBoard({
    super.key,
    required this.data,
    required this.month,
    required this.now,
    this.staffId,
    required this.onAppt,
    required this.onBlock,
    required this.onDay,
    this.menuFor,
  });

  final CalendarData data;

  /// Any day of the month shown.
  final DateTime month;
  final DateTime now;
  final String? staffId;
  final ValueChanged<Appointment> onAppt;
  final ValueChanged<TimeBlock> onBlock;

  /// A click on a day, or on its "more": open that day.
  final ValueChanged<DateTime> onDay;
  final List<AppMenuEntry> Function(Appointment a)? menuFor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titles = ref.watch(projectTitlesProvider);
    final marked = ref.watch(blacklistProvider).value ?? const {};
    final first = DateTime(month.year, month.month);
    final start = weekStart(first);
    final end = addDays(weekStart(DateTime(month.year, month.month + 1, 0)), 7);
    final today = dateOnly(now);
    final days = <MonthGridDay>[];
    for (var d = start; d.isBefore(end); d = addDays(d, 1)) {
      final closure = data.closureOn(d);
      final closed = closure != null || isSaturday(d);
      final events = <TimeGridEvent>[];
      if (!closed) {
        for (final e in data.agendaOn(d, staffId: staffId)) {
          final a = e.appt;
          if (a != null) {
            if (!CalWeekGrid.shown(a)) continue;
            final project = a.projectLine(titles[a.projectId]);
            events.add(
              TimeGridEvent(
                start: e.startMinutes,
                end: e.endMinutes,
                title: a.forWhom,
                colorKey: a.staffId,
                tentative: a.status == ApptStatus.pending,
                warning: marked.containsKey(a.customerId),
                tooltip: [
                  a.forWhom,
                  '${a.plainRange} · ${a.artist}',
                  ?project,
                  if (a.status == ApptStatus.pending) 'ממתין לאישור',
                  if (marked.containsKey(a.customerId)) 'לקוח מושחר',
                ].join('\n'),
                onTap: () => onAppt(a),
                menu: menuFor?.call(a) ?? const [],
              ),
            );
          } else {
            final b = e.block!;
            events.add(
              TimeGridEvent(
                start: e.startMinutes,
                end: e.endMinutes,
                title: b.reason,
                blocked: true,
                tooltip: [b.reason, '${b.plainRange}${b.staffName == null ? '' : ' · ${b.staffName}'}'].join('\n'),
                onTap: () => onBlock(b),
              ),
            );
          }
        }
      }
      days.add(
        MonthGridDay(
          date: d,
          inMonth: d.month == month.month,
          today: sameDay(d, today),
          closedLabel: closure?.reason ?? (isSaturday(d) ? 'סגור' : null),
          events: events,
          onTap: () => onDay(d),
        ),
      );
    }
    return MonthGrid(weekdays: [for (var i = 0; i < 7; i++) weekdayName(addDays(start, i))], days: days);
  }
}
