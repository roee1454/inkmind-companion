import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../../team/logic/team_format.dart' show dayName;
import '../data/customer_bot_models.dart';

/// One whole-number setting of the bot: the server's key, how the screen names it and the range the server accepts.
class BotTimingField {
  const BotTimingField(
    this.key,
    this.label,
    this.helper,
    this.min,
    this.max,
    this.read,
  );

  final String key;
  final String label;
  final String helper;
  final int min;
  final int max;
  final int Function(CustomerBotSettings) read;
}

final botTimingFields = <BotTimingField>[
  BotTimingField(
    'bookingHorizonDays',
    'כמה ימים קדימה הבוט מציע מועדים',
    'ימים · בין 1 ל-730',
    1,
    730,
    (s) => s.bookingHorizonDays,
  ),
  BotTimingField(
    'holdHours',
    'כמה זמן מועד נשאר משוריין',
    'שעות · בין 1 ל-336. אם לא הושלם מה שחסר, המועד משתחרר.',
    1,
    336,
    (s) => s.holdHours,
  ),
  BotTimingField(
    'requestNudgeHours',
    'תזכורת ללקוח שלא ענה',
    'שעות עד שהבוט שולח תזכורת · בין 1 ל-336',
    1,
    336,
    (s) => s.requestNudgeHours,
  ),
  BotTimingField(
    'requestAbandonHours',
    'עד שבקשה נחשבת נטושה',
    'שעות · בין 1 ל-1,440. צריך להיות אחרי התזכורת.',
    1,
    1440,
    (s) => s.requestAbandonHours,
  ),
  BotTimingField(
    'waitlistOfferMinutes',
    'כמה זמן ללקוח מרשימת ההמתנה לענות להצעה',
    'דקות · בין 5 ל-1,440',
    5,
    1440,
    (s) => s.waitlistOfferMinutes,
  ),
  BotTimingField(
    'waitlistExpiryDays',
    'עד מתי לקוח נשאר ברשימת ההמתנה',
    'ימים · בין 1 ל-365',
    1,
    365,
    (s) => s.waitlistExpiryDays,
  ),
  BotTimingField(
    'staffIdleReminderHours',
    'תזכורת לצוות על כרטיס שממתין',
    'שעות · בין 1 ל-72',
    1,
    72,
    (s) => s.staffIdleReminderHours,
  ),
  BotTimingField(
    'proofReviewReminderHours',
    'תזכורת לצוות על אישור תשלום שממתין',
    'שעות · בין 1 ל-72',
    1,
    72,
    (s) => s.proofReviewReminderHours,
  ),
];

/// A deposit per kind of appointment: the server's key and the name on the screen.
class BotDepositField {
  const BotDepositField(this.key, this.label, this.read);

  final String key;
  final String label;
  final int? Function(CustomerBotSettings) read;
}

final botDepositFields = <BotDepositField>[
  BotDepositField(
    'depositConsultation',
    'פגישת ייעוץ',
    (s) => s.depositConsultation,
  ),
  BotDepositField('depositSession', 'קעקוע', (s) => s.depositSession),
  BotDepositField('depositTouchUp', 'טאצ׳אפ', (s) => s.depositTouchUp),
];

String botLevelLabel(BotLevel l) => switch (l) {
  BotLevel.off => 'כבוי',
  BotLevel.supervised => 'בפיקוח',
  BotLevel.free => 'חופשי',
};

String botLevelDescription(BotLevel l) => switch (l) {
  BotLevel.off => 'הבוט שותק. הצוות עונה ללקוחות בעצמו.',
  BotLevel.supervised => 'הבוט מכין תשובה, והיא ממתינה בשיחה עד שמישהו מהצוות שולח אותה, עורך אותה או מוחק אותה.',
  BotLevel.free => 'הבוט שולח את התשובות בעצמו, ומעביר לצוות מה שדורש החלטה.',
};

/// "יום ראשון" for 0, the way the server counts weekdays.
String botDayName(int day) => dayName(day);

/// A whole number from what was typed (thousands separators allowed), or null when it is not one.
int? parseWhole(String text) {
  final t = text.trim().replaceAll(',', '');
  return RegExp(r'^\d{1,9}$').hasMatch(t) ? int.parse(t) : null;
}

/// "24, 6" → [6, 24] (ascending, the way the server stores them), or null when a part is not a number.
List<int>? parseHourList(String text) {
  final t = text.trim();
  if (t.isEmpty) return const [];
  final out = <int>[];
  for (final part in t.split(RegExp(r'[,،\s]+'))) {
    if (part.isEmpty) continue;
    final v = parseWhole(part);
    if (v == null) return null;
    out.add(v);
  }
  return out..sort();
}

TimeOfDay parseHm(String hm) {
  final p = hm.split(':');
  return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
}

/// The `{names}` in [text] that [allowed] does not hold.
List<String> unknownPlaceholders(String text, List<String> allowed) => [
  for (final m in RegExp(r'\{(\w+)\}').allMatches(text))
    if (!allowed.contains(m.group(1))) m.group(1)!,
];
