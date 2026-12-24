import 'package:material_ui/material_ui.dart' show TimeOfDay;

import '../../team/logic/team_format.dart' show dayName;
import '../data/customer_bot_models.dart';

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

/// The same in one short line, for a phone.
String botLevelShort(BotLevel l) => switch (l) {
  BotLevel.off => 'הצוות עונה ללקוחות בעצמו.',
  BotLevel.supervised => 'הבוט מנסח, והצוות שולח.',
  BotLevel.free => 'הבוט עונה בעצמו.',
};

/// The studio's context on one row: where its text starts, or that nothing was written yet.
String botContextSummary(String text) {
  final first = text.split('\n').map((l) => l.trim()).firstWhere((l) => l.isNotEmpty, orElse: () => '');
  return first.isEmpty ? 'עוד לא נכתב' : first;
}

/// How far the studio's context runs past its limit, or null while it fits. Counted as the field's own counter counts,
/// spaces at the ends included, so the two numbers on the page agree.
String? botContextTooLong(String text) {
  final over = text.length - botContextMax;
  return over <= 0 ? null : (over == 1 ? 'ארוך מדי בתו אחד. קצרו את הטקסט כדי לשמור.' : 'ארוך מדי ב-$over תווים. קצרו את הטקסט כדי לשמור.');
}

/// "יום ראשון" for 0, the way the server counts weekdays.
String botDayName(int day) => dayName(day);

/// A whole number from what was typed (thousands separators allowed), or null when it is not one.
int? parseWhole(String text) {
  final t = text.trim().replaceAll(',', '');
  return RegExp(r'^\d{1,9}$').hasMatch(t) ? int.parse(t) : null;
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
