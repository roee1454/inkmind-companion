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
