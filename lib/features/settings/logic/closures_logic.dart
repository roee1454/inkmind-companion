import '../data/settings_models.dart';

/// The next day a closure applies on or after [today]: a one-time closure has one day, a recurring one comes back every
/// year on the same month and day. Null for a one-time closure that has passed.
DateTime? nextOccurrence(Closure c, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final d = c.day;
  if (!c.isRecurring) return d.isBefore(day) ? null : d;
  // 29 February has no day in most years: it falls on the 1st of March there, like the server's month-and-day match never does,
  // so it is shown on 29 February only in leap years.
  for (var year = day.year; year <= day.year + 8; year++) {
    final candidate = DateTime(year, d.month, d.day);
    if (candidate.month == d.month && !candidate.isBefore(day)) return candidate;
  }
  return null;
}

/// The closures ahead (soonest first, each with the day it next applies) and the one-time ones already behind (latest first).
({List<(Closure, DateTime)> upcoming, List<Closure> past}) splitClosures(List<Closure> all, DateTime today) {
  final upcoming = <(Closure, DateTime)>[];
  final past = <Closure>[];
  for (final c in all) {
    final next = nextOccurrence(c, today);
    if (next == null) {
      past.add(c);
    } else {
      upcoming.add((c, next));
    }
  }
  upcoming.sort((a, b) => a.$2.compareTo(b.$2));
  past.sort((a, b) => b.date.compareTo(a.date));
  return (upcoming: upcoming, past: past);
}

/// Holidays that are not closures yet, grouped by the year they fall in.
Map<int, List<Holiday>> newHolidaysByYear(List<Holiday> holidays, List<Closure> closures) {
  final taken = {for (final c in closures) c.date};
  final byYear = <int, List<Holiday>>{};
  for (final h in holidays) {
    if (taken.contains(h.date)) continue;
    (byYear[int.parse(h.date.substring(0, 4))] ??= []).add(h);
  }
  return byYear;
}
