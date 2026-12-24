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
    if (candidate.month == d.month && !candidate.isBefore(day))
      return candidate;
  }
  return null;
}

/// The closures ahead (soonest first, each with the day it next applies) and the one-time ones already behind (latest first).
({List<(Closure, DateTime)> upcoming, List<Closure> past}) splitClosures(
  List<Closure> all,
  DateTime today,
) {
  final upcoming = <(Closure, DateTime)>[];
  final past = <Closure>[];
  for (final c in all) {
    // The days of a holiday the studio closes for every year are one row, see [holidayClosures].
    if (c.holidayKey != null) continue;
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

/// A holiday the studio is closed for every year: all its closures as one row. [next] is the first closed day of the next
/// occurrence and [days] how many days in a row that is.
class HolidayClosure {
  const HolidayClosure({
    required this.key,
    required this.name,
    required this.next,
    required this.days,
  });

  final String key;
  final String name;
  final DateTime next;
  final int days;
}

DateTime _utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// How many days from [today] to [day]: 0 for today, less than 0 for a day that has passed. Counted on the calendar and not
/// in hours, because the day the clocks go forward has only 23 of them.
int daysAway(DateTime day, DateTime today) => _utc(day).difference(_utc(today)).inDays;

/// "היום", "מחר", "בעוד 9 ימים", "לפני 30 ימים".
String daysAwayWords(int days) => switch (days) {
  0 => 'היום',
  1 => 'מחר',
  -1 => 'אתמול',
  > 0 => 'בעוד $days ימים',
  _ => 'לפני ${-days} ימים',
};

/// One line of the computer's lists: a closed day, or a holiday with all its days.
class ClosureLine {
  const ClosureLine({required this.name, required this.day, this.days = 1, required this.repeats, this.closure, this.holiday});

  final String name;
  final DateTime day;
  final int days;

  /// Whether it comes back, in words.
  final String repeats;

  /// What the line opens: one of the two.
  final Closure? closure;
  final HolidayClosure? holiday;
}

/// What the page lists on a computer: what is coming, days and holidays together and the soonest first, and the days behind,
/// the latest first.
({List<ClosureLine> upcoming, List<ClosureLine> past}) closureLines(List<Closure> all, DateTime today) {
  final parts = splitClosures(all, today);
  ClosureLine line(Closure c, DateTime day) => ClosureLine(name: closureName(c.reason), day: day, repeats: c.isRecurring ? 'כל שנה' : 'פעם אחת', closure: c);
  return (
    upcoming: [
      for (final (c, next) in parts.upcoming) line(c, next),
      for (final h in holidayClosures(all, today)) ClosureLine(name: h.name, day: h.next, days: h.days, repeats: 'חג, כל שנה', holiday: h),
    ]..sort((a, b) => a.day.compareTo(b.day)),
    past: [for (final c in parts.past) line(c, c.day)],
  );
}

/// Nothing to list on the page: no closures, or only the days of holidays that are behind.
bool noClosures(List<Closure> all, DateTime today) {
  final lines = closureLines(all, today);
  return lines.upcoming.isEmpty && lines.past.isEmpty;
}

/// What a closed day is called: its reason, or that the studio is closed when nobody wrote one.
String closureName(String? reason) {
  final r = (reason ?? '').trim();
  return r.isEmpty ? 'סגור' : r;
}

/// The holidays the studio is closed for, soonest first. One whose closures are all behind us is left out.
List<HolidayClosure> holidayClosures(List<Closure> all, DateTime today) {
  final day = DateTime(today.year, today.month, today.day);
  final byKey = <String, List<Closure>>{};
  for (final c in all) {
    final key = c.holidayKey;
    if (key != null && !c.day.isBefore(day)) (byKey[key] ??= []).add(c);
  }
  final out = <HolidayClosure>[];
  for (final e in byKey.entries) {
    final rows = e.value..sort((a, b) => a.date.compareTo(b.date));
    var days = 1;
    while (days < rows.length &&
        _utc(rows[days].day).difference(_utc(rows[days - 1].day)).inDays == 1) {
      days++;
    }
    out.add(
      HolidayClosure(
        key: e.key,
        name: (rows.first.reason ?? '').trim().isEmpty
            ? e.key
            : rows.first.reason!.trim(),
        next: rows.first.day,
        days: days,
      ),
    );
  }
  return out..sort((a, b) => a.next.compareTo(b.next));
}
