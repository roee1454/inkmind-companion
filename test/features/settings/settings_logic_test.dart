import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/logic/closures_logic.dart';
import 'package:companion/features/settings/logic/settings_format.dart';
import 'package:flutter_test/flutter_test.dart';

Closure closure(String date, {bool recurring = false, String id = 'x'}) =>
    Closure(
      id: id,
      date: date,
      reason: null,
      isRecurring: recurring,
      fromHolidays: false,
    );

void main() {
  final today = DateTime(2026, 6, 15);

  group('when a closure applies next', () {
    test('a one-time day ahead applies on that day, today included; one behind has passed', () {
      expect(
        nextOccurrence(closure('2026-06-20'), today),
        DateTime(2026, 6, 20),
      );
      expect(
        nextOccurrence(closure('2026-06-15'), today),
        DateTime(2026, 6, 15),
      );
      expect(nextOccurrence(closure('2026-06-14'), today), isNull);
    });

    test(
      'a yearly one comes back every year on the same day, and never passes',
      () {
        expect(
          nextOccurrence(closure('2020-01-01', recurring: true), today),
          DateTime(2027, 1, 1),
        );
        expect(
          nextOccurrence(closure('2020-06-15', recurring: true), today),
          DateTime(2026, 6, 15),
        );
        expect(
          nextOccurrence(closure('2020-12-25', recurring: true), today),
          DateTime(2026, 12, 25),
        );
      },
    );

    test('29 February applies only in leap years', () {
      expect(
        nextOccurrence(closure('2024-02-29', recurring: true), today),
        DateTime(2028, 2, 29),
      );
    });
  });

  test('the list is split into what is ahead (soonest first) and what is behind (latest first)', () {
    final parts = splitClosures([
      closure('2026-09-01', id: 'late'),
      closure('2026-06-20', id: 'soon'),
      closure('2020-01-01', recurring: true, id: 'yearly'),
      closure('2026-01-01', id: 'old'),
      closure('2025-01-01', id: 'older'),
    ], today);
    expect(
      [for (final u in parts.upcoming) u.$1.id],
      ['soon', 'late', 'yearly'],
    );
    expect([for (final p in parts.past) p.id], ['old', 'older']);
  });

  test('how far a day is counts days of the calendar, also over the day the clocks change', () {
    expect(daysAwayWords(daysAway(DateTime(2027, 4, 22), DateTime(2026, 12, 24, 21, 30))), 'בעוד 119 ימים');
    expect(daysAwayWords(daysAway(DateTime(2026, 12, 24), DateTime(2026, 12, 24, 21, 30))), 'היום');
    expect(daysAwayWords(daysAway(DateTime(2026, 12, 25), DateTime(2026, 12, 24, 21, 30))), 'מחר');
    expect(daysAwayWords(daysAway(DateTime(2026, 12, 23), DateTime(2026, 12, 24))), 'אתמול');
    expect(daysAwayWords(daysAway(DateTime(2026, 11, 24), DateTime(2026, 12, 24))), 'לפני 30 ימים');
  });

  group('holidays the studio is closed for every year', () {
    Closure day(String date, String key) => Closure(
      id: '$key$date',
      date: date,
      reason: ' פסח ',
      isRecurring: false,
      fromHolidays: true,
      holidayKey: key,
    );

    test('one holiday is one row: the next occurrence, how many days in a row, and not the days behind', () {
      final all = [
        day('2026-04-22', 'pesach'),
        day('2026-04-23', 'pesach'),
        day('2027-04-11', 'pesach'),
        day('2027-04-12', 'pesach'),
        day('2027-04-13', 'pesach'),
        day('2026-10-11', 'yom-kippur'),
      ];
      final rows = holidayClosures(all, DateTime(2026, 6, 15));
      expect(
        [for (final r in rows) (r.key, r.next, r.days)],
        [
          ('yom-kippur', DateTime(2026, 10, 11), 1),
          ('pesach', DateTime(2027, 4, 11), 3),
        ],
      );
      expect(rows.last.name, 'פסח', reason: 'the name is the reason, trimmed');
    });

    test('a holiday whose days are all behind us has no row, and its days are not listed as one-off closures', () {
      final all = [
        day('2025-04-22', 'pesach'),
        closure('2026-07-01', id: 'mine'),
      ];
      expect(holidayClosures(all, today), isEmpty);
      final parts = splitClosures(all, today);
      expect([for (final u in parts.upcoming) u.$1.id], ['mine']);
      expect(parts.past, isEmpty);
    });
  });

  group('words for numbers', () {
    test('cancellation', () {
      expect(cancellationLabel(0), 'ביטול חינם בכל שלב');
      expect(cancellationLabel(24), 'ביטול חינם עד 24 שעות לפני התור');
      expect(cancellationLabel(72), 'ביטול חינם עד 3 ימים לפני התור');
      expect(cancellationLabel(60), 'ביטול חינם עד 60 שעות לפני התור');
    });

    test('validity of the health declaration', () {
      expect(validityLabel(-1), 'לא פג תוקף');
      expect(validityLabel(0), 'חידוש בכל תור');
      expect(validityLabel(12), 'שנה');
      expect(validityLabel(6), '6 חודשים');
    });

    test('counts', () {
      expect(closuresCount(0), 'אין ימי סגירה');
      expect(closuresCount(1), 'יום סגירה אחד');
      expect(closuresCount(4), '4 ימי סגירה');
      expect(faqCount(1), 'שאלה אחת');
      expect(faqCount(3), '3 שאלות');
    });

    test('dates are written the way the server reads them', () {
      expect(isoDate(DateTime(2026, 3, 5)), '2026-03-05');
    });

    test('how long ago', () {
      final now = DateTime(2026, 6, 15, 12);
      expect(
        ago(now.subtract(const Duration(seconds: 10)), now: now),
        'ממש עכשיו',
      );
      expect(
        ago(now.subtract(const Duration(minutes: 7)), now: now),
        'לפני 7 דקות',
      );
      expect(ago(now.subtract(const Duration(hours: 1)), now: now), 'לפני שעה');
      expect(
        ago(now.subtract(const Duration(hours: 5)), now: now),
        'לפני 5 שעות',
      );
    });
  });
}
