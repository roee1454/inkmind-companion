import '../../team/logic/team_format.dart' show dayName, fullDate;

/// The words the settings pages use for numbers the server stores.

/// "ביטול חינם בכל שלב" / "ביטול חינם עד 24 שעות לפני התור".
String cancellationLabel(int hours) => switch (hours) {
  0 => 'ביטול חינם בכל שלב',
  < 48 => 'ביטול חינם עד $hours שעות לפני התור',
  _ when hours % 24 == 0 => 'ביטול חינם עד ${hours ~/ 24} ימים לפני התור',
  _ => 'ביטול חינם עד $hours שעות לפני התור',
};

/// The short form for a choice list: "24 שעות", "3 ימים".
String hoursLabel(int hours) => switch (hours) {
  0 => 'בלי הגבלה',
  1 => 'שעה',
  24 => 'יום',
  _ when hours % 24 == 0 => '${hours ~/ 24} ימים',
  _ => '$hours שעות',
};

String validityLabel(int months) => switch (months) {
  -1 => 'לא פג תוקף',
  0 => 'חידוש בכל תור',
  1 => 'חודש',
  12 => 'שנה',
  24 => 'שנתיים',
  _ => '$months חודשים',
};

/// "יום שישי · 25 בדצמבר 2026".
String closureDateLabel(DateTime d) =>
    '${dayName(d.weekday % 7)} · ${fullDate(d)}';

/// "יום שישי, 25 בדצמבר 2026": the same day on a computer, where the dot stands between two facts.
String closureDay(DateTime d) => '${dayName(d.weekday % 7)}, ${fullDate(d)}';

/// A date as the server writes it: `2026-12-25`.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// "25 בדצמבר" (a recurring closure has no year that matters).
String dayMonth(DateTime d) {
  final full = fullDate(d);
  return full.substring(0, full.lastIndexOf(' '));
}

String closuresCount(int n) => switch (n) {
  0 => 'אין ימי סגירה',
  1 => 'יום סגירה אחד',
  _ => '$n ימי סגירה',
};

String faqCount(int n) => switch (n) {
  0 => 'אין שאלות עדיין',
  1 => 'שאלה אחת',
  _ => '$n שאלות',
};

/// "לפני 5 דקות" for the error log; older than a day gives the date.
String ago(DateTime at, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(at);
  if (diff.inMinutes < 1) return 'ממש עכשיו';
  if (diff.inMinutes < 60) return 'לפני ${diff.inMinutes} דקות';
  if (diff.inHours < 24)
    return diff.inHours == 1 ? 'לפני שעה' : 'לפני ${diff.inHours} שעות';
  return fullDate(at);
}

/// Where a WhatsApp error came from, in words.
String whatsappSourceLabel(String source) => switch (source) {
  'webhook_signature' => 'חתימת webhook',
  'webhook_processing' => 'עיבוד הודעה נכנסת',
  'test_connection' => 'בדיקת חיבור',
  'conversation_turn_queue' => 'תור השיחות',
  _ => source,
};

/// A Hebrew sentence that quotes Latin words (Meta's own error text): each quote keeps its direction and its punctuation.
String isolateLatin(String text) => text.replaceAllMapped(
  RegExp(r"""[A-Za-z][A-Za-z0-9 _.,:;#()\[\]{}'/=&?-]*[A-Za-z0-9.)\]}]"""),
  (m) => '\u2066${m[0]}\u2069',
);
