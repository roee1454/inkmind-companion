import '../data/calendar_models.dart';
import 'calendar_format.dart';

/// Start times (every 30 minutes) an artist can take for [minutes] on [day], with the busy ones marked taken.
/// The server has no slots endpoint for staff: this follows the artist's hours, their appointments and time blocks.
List<SlotOption> slotsFor(CalendarData data, DateTime day, String? staffId, int minutes, {String? ignoreId, DateTime? now}) {
  final staff = data.staffById(staffId);
  if (staff == null || data.closureOn(day) != null) return const [];
  final hours = staff.hoursOn(day);
  if (hours == null) return const [];
  final busy = busyRanges(data, day, staffId!, ignoreId: ignoreId);
  final out = <SlotOption>[];
  for (var s = hours.$1; s + minutes <= hours.$2; s += 30) {
    final past = now != null && sameDay(day, now) && s <= now.hour * 60 + now.minute;
    out.add(SlotOption(s, taken: past || busy.any((r) => s < r.$2 && s + minutes > r.$1)));
  }
  return out;
}

/// Minutes-of-day ranges the artist is busy on [day] (open appointments and time blocks).
List<(int, int)> busyRanges(CalendarData data, DateTime day, String staffId, {String? ignoreId}) => [
  for (final a in data.appointmentsOn(day, staffId: staffId))
    if (a.isOpen && a.id != ignoreId) (a.startMinutes, a.startMinutes + a.minutes),
  for (final b in data.blocksOn(day, staffId: staffId)) (b.startMinutes, b.endMinutes),
];

/// Why [startMinutes]..+[minutes] cannot be booked without an exception, or null when it is free.
String? conflictReason(CalendarData data, DateTime day, String staffId, int startMinutes, int minutes, {String? ignoreId}) {
  if (data.closureOn(day) != null) return 'הסטודיו סגור ביום הזה.';
  final hours = data.staffById(staffId)?.hoursOn(day);
  if (hours == null) return 'האמן לא עובד ביום הזה.';
  if (startMinutes < hours.$1 || startMinutes + minutes > hours.$2) return 'השעה מחוץ לשעות העבודה של האמן.';
  for (final b in data.blocksOn(day, staffId: staffId)) {
    if (startMinutes < b.endMinutes && startMinutes + minutes > b.startMinutes) return 'השעה חופפת לחסימת זמן של האמן.';
  }
  for (final a in data.appointmentsOn(day, staffId: staffId)) {
    if (a.isOpen && a.id != ignoreId && startMinutes < a.startMinutes + a.minutes && startMinutes + minutes > a.startMinutes) return 'בשעה הזאת יש כבר תור של האמן.';
  }
  return null;
}
