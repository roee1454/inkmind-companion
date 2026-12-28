import 'package:chat_export/export/remaining_time.dart';
import 'package:chat_export/widgets/words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('says nothing before it can know', () {
    expect(remainingTime(percent: 1, elapsed: const Duration(minutes: 5)), isNull);
    expect(remainingTime(percent: 20, elapsed: const Duration(seconds: 5)), isNull);
    expect(remainingTime(percent: 100, elapsed: const Duration(minutes: 5)), isNull);
  });

  test('goes by the time so far', () {
    expect(remainingTime(percent: 25, elapsed: const Duration(minutes: 5)), const Duration(minutes: 15));
  });

  test('is said no finer than it is known', () {
    const said = {
      20: 'עוד פחות מדקה',
      100: 'עוד כשתי דקות',
      290: 'עוד כ־5 דקות',
      12 * 60: 'עוד כ־10 דקות',
      28 * 60: 'עוד כ־30 דקות',
      58 * 60: 'עוד כשעה',
      90 * 60: 'עוד כשעה וחצי',
      2 * 3600: 'עוד כשעתיים',
      4 * 3600: 'עוד כ־4 שעות',
    };
    said.forEach((seconds, words) => expect(remainingWords(Duration(seconds: seconds)), words));
  });

  test('numbers and days', () {
    expect([count(7), count(1234), count(1234567)], ['7', '1,234', '1,234,567']);
    expect(dayWords(DateTime(2026, 12, 3)), '3 בדצמבר 2026');
  });
}
