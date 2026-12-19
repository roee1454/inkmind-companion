import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../../projects/state/projects_state.dart' show projectTitlesProvider;
import '../data/calendar_models.dart';
import '../logic/calendar_format.dart';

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
              tooltip: [
                a.forWhom,
                '${a.plainRange} · ${a.artist}',
                ?project,
                if (a.status == ApptStatus.pending) 'ממתין לאישור',
              ].join('\n'),
              onTap: () => onAppt(a),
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
