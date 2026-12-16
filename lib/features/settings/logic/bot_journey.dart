import 'package:material_ui/material_ui.dart' show IconData;

import '../../../ui/ui.dart' show AppIcons;
import '../../team/logic/team_format.dart' show dayName;
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';

/// The customer's way through the bot, in the order they meet it. Each step opens its own page with the settings and
/// the messages that belong to it.
enum BotStep {
  inquiry('פנייה ושאלות', 'לקוח כותב בפעם הראשונה, שואל שאלה או מתחיל לבקש תור.', AppIcons.chat),
  slot('בחירת מועד', 'הבוט מבין מה הלקוח רוצה ומציע מועדים פנויים מהיומן של המקעקע.', AppIcons.calendar),
  hold('שריון המועד', 'המועד נשמר ללקוח עד שהוא ממלא הצהרה ומשלם מקדמה.', AppIcons.clock),
  formDeposit(
    'הצהרה ומקדמה',
    'כדי לאשר את המועד הלקוח ממלא הצהרת בריאות ומשלם מקדמה, באיזה סדר שנוח לו.',
    AppIcons.wallet,
  ),
  booked('התור נקבע', 'התור סגור. מכאן הבוט רק מזכיר, ועונה אם הלקוח כותב.', AppIcons.check),
  cancel('ביטול או שינוי', 'הלקוח מבקש לבטל או להזיז, או שהסטודיו מבטל.', AppIcons.closures),
  after('אחרי הקעקוע', 'אחרי הסשן: החלמה, הסשן הבא בפרויקט, טאץ׳-אפ וביקורת.', AppIcons.sparkle);

  const BotStep(this.title, this.intro, this.icon);

  final String title;
  final String intro;
  final IconData icon;

  /// 1 to 7, as the page and its address count them.
  int get number => index + 1;

  static BotStep? ofNumber(int n) => n >= 1 && n <= values.length ? values[n - 1] : null;

  /// The fixed texts the bot sends in this step.
  List<BotTextKey> get texts => [
    for (final t in BotTextKey.values)
      if (stepOfText(t) == this) t,
  ];

  /// The WhatsApp templates the bot sends in this step (after 24 hours of silence a template replaces a free message).
  List<BotTemplate> get templates => [
    for (final t in BotTemplate.values)
      if (t.step == this) t,
  ];
}

BotStep stepOfText(BotTextKey t) => switch (t) {
  BotTextKey.slotConfirmation || BotTextKey.depositNotice => BotStep.slot,
  BotTextKey.holdReminder || BotTextKey.holdExpired => BotStep.hold,
  BotTextKey.healthFormRequest || BotTextKey.paymentDetails => BotStep.formDeposit,
  BotTextKey.bookingConfirmed || BotTextKey.appointmentReminder => BotStep.booked,
  BotTextKey.studioCancelled => BotStep.cancel,
};

/// The Meta templates the bot engine sends (server `ENGINE_TEMPLATES`), by their name on Meta.
enum BotTemplate {
  nudge('booking_nudge', 'תזכורת אחרי שקט', 'כשהלקוח לא ענה בזמן שנקבע.', BotStep.inquiry),
  waitlistOffer('waitlist_slot_held', 'הצעת מועד מרשימת ההמתנה', 'כשהתפנה מועד שמתאים לבקשה.', BotStep.slot),
  waitlistRemoved('waitlist_request_closed', 'יצא מרשימת ההמתנה', 'אחרי שתי הצעות שלא נענו.', BotStep.slot),
  waitlistExpired('waitlist_request_ended', 'ההמתנה נגמרה', 'כשתקופת ההמתנה עברה בלי מועד.', BotStep.slot),
  holdReminder('hold_reminder', 'תזכורת לשריון', 'במקום ההודעה הקבועה, אחרי 24 שעות שקט.', BotStep.hold),
  holdExpired('hold_released', 'השריון פג', 'במקום ההודעה הקבועה, אחרי 24 שעות שקט.', BotStep.hold),
  reminder3d('appointment_reminder_3d', 'תזכורת, 3 ימים לפני', 'ב-10:00, שלושה ימים לפני התור.', BotStep.booked),
  reminder1d('appointment_reminder_1d', 'תזכורת, יום לפני', 'ב-10:00, יום לפני התור.', BotStep.booked),
  nextSession('healing_check_next_session', 'בדיקת החלמה', 'בסוף ההחלמה, כשיש עוד סשן בפרויקט.', BotStep.after),
  review('review_request', 'בקשת ביקורת', 'שלושה ימים אחרי הסשן האחרון.', BotStep.after);

  const BotTemplate(this.name, this.label, this.when, this.step);

  final String name;
  final String label;
  final String when;
  final BotStep step;

  /// The approved Hebrew copy on Meta, or null while it is not approved (Meta lists only approved ones).
  WhatsAppTemplate? approvedIn(List<WhatsAppTemplate> approved) {
    for (final t in approved) {
      if (t.name == name && t.language.startsWith('he') && t.approved) return t;
    }
    return null;
  }
}

/// Values the preview fills a text with: a customer, a day five days from now at noon, and the settings themselves.
class BotSample {
  BotSample({required this.bot, this.paymentInstructions, this.formUrl, this.reviewLink, DateTime? now})
    : day = (now ?? DateTime.now()).add(const Duration(days: 5));

  final CustomerBotSettings bot;
  final String? paymentInstructions;
  final String? formUrl;
  final String? reviewLink;
  final DateTime day;

  static const customer = 'דנה';
  static const artist = 'המקעקע';
  static const time = '12:00';

  String get weekday => dayName(day.weekday % 7).replaceFirst('יום ', '');
  String get date => '${day.day}.${day.month}';
  int get hoursLeft => bot.holdHours - (bot.holdReminderHours.isEmpty ? 0 : bot.holdReminderHours.first);

  Map<String, String> get values => {
    'kind': 'קעקוע',
    'artist': artist,
    'weekday': weekday,
    'date': date,
    'time': time,
    'deposit': bot.depositSession == null ? 'בלי מקדמה' : '₪${bot.depositSession}',
    'link': (formUrl ?? '').trim().isEmpty ? '(קישור לטופס)' : formUrl!.trim(),
    'paymentInstructions': (paymentInstructions ?? '').trim().isEmpty
        ? '(הוראות התשלום)'
        : paymentInstructions!.trim(),
    'hoursLeft': '$hoursLeft',
  };

  /// A fixed text with its `{names}` filled.
  /// A name the text does not take is left out, as the server does.
  String fill(String text) =>
      text.replaceAllMapped(RegExp(r'\s?\{(\w+)\}'), (m) {
        final v = values[m.group(1)];
        return v == null ? '' : m.group(0)!.replaceFirst('{${m.group(1)}}', v);
      }).trim();

  /// A template body with its `{{n}}` parameters filled the way the server fills them.
  String fillTemplate(BotTemplate t, String body) {
    final params = switch (t) {
      BotTemplate.reminder3d => [customer, '$weekday $date', time, artist],
      BotTemplate.reminder1d => [customer, time, artist],
      BotTemplate.holdReminder => [customer, '$weekday $date', time, '$hoursLeft'],
      BotTemplate.holdExpired => [customer, '$weekday $date'],
      BotTemplate.waitlistOffer => [customer, '$weekday $date', time],
      BotTemplate.review => [customer, (reviewLink ?? '').trim().isEmpty ? '(קישור לביקורת)' : reviewLink!.trim()],
      _ => [customer],
    };
    return body.replaceAllMapped(RegExp(r'\{\{(\d+)\}\}'), (m) {
      final i = int.parse(m.group(1)!) - 1;
      return i >= 0 && i < params.length ? params[i] : m.group(0)!;
    });
  }
}

// ── the words for numbers ──

String botHours(int h) => switch (h) {
  1 => 'שעה',
  2 => 'שעתיים',
  _ => '$h שעות',
};

String botDays(int d) => switch (d) {
  1 => 'יום',
  2 => 'יומיים',
  <= 10 => '$d ימים',
  _ => '$d יום',
};

String botMinutes(int m) => m % 60 == 0 ? botHours(m ~/ 60) : '$m דקות';

String botMonths(int m) => switch (m) {
  1 => 'חודש',
  2 => 'חודשיים',
  _ => '$m חודשים',
};

String botMoney(int? amount) => amount == null ? 'בלי' : '₪$amount';

/// "אחרי 12 ו-20 שעות" (reminders count from the start of the hold).
String botReminderList(List<int> hours) {
  if (hours.isEmpty) return 'בלי';
  if (hours.length == 1) return 'אחרי ${botHours(hours.first)}';
  final head = hours.sublist(0, hours.length - 1).join(', ');
  return 'אחרי $head ו-${hours.last} שעות';
}

/// Choices offered on the wheel for a number, with the saved value always among them.
List<int> withCurrent(List<int> choices, int current) => {...choices, current}.toList()..sort();

const nudgeChoices = [2, 4, 6, 12, 24, 36, 48, 72];
const abandonChoices = [24, 48, 72, 96, 120, 168, 336];
const horizonChoices = [14, 30, 45, 60, 90, 120, 180, 365];
const holdChoices = [6, 12, 24, 36, 48, 72, 96, 168];
const reminderChoices = [1, 2, 4, 6, 12, 18, 20, 24, 36, 48, 72];
const waitlistOfferChoices = [15, 30, 60, 120, 180, 240, 360, 720, 1440];
const waitlistExpiryChoices = [7, 14, 30, 60, 90, 180, 365];
const staffReminderChoices = [1, 2, 3, 4, 6, 8, 12, 24];
const healingChoices = [7, 10, 14, 21, 28, 30, 45, 60];
const touchUpDaysChoices = [14, 30, 45, 60, 90, 120, 180];

/// Hours before the visit that the customer can still cancel or move through the bot.
const cancellationChoices = [0, 12, 24, 48, 72, 168];

/// How long a signed declaration stays valid, in months (-1 never, 0 every visit).
const validityChoices = [-1, 0, 6, 12, 24];

String cancellationValue(int hours) => switch (hours) {
  0 => 'בכל שלב',
  _ => '${botHours(hours)} לפני',
};

/// A link is empty (clears it) or starts with http:// or https://, as the server's check does.
String? linkCheck(String text) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final uri = Uri.tryParse(t);
  return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.contains('.')
      ? null
      : 'נא להזין קישור תקין (מתחיל ב-https://)';
}

/// A link without its scheme, for a row.
String shortLink(String? url) {
  final t = (url ?? '').trim();
  return t.replaceFirst(RegExp(r'^https?://'), '');
}

// ── hours ──

const _dayLetters = ['א׳', 'ב׳', 'ג׳', 'ד׳', 'ה׳', 'ו׳', 'ש׳'];

/// "א׳–ה׳ 09:00–21:00 · ו׳ 09:00–14:00": the week in one line, days with the same hours together.
String hoursSummary(BotScheduleMode mode, List<BotWindow> windows) {
  if (mode == BotScheduleMode.alwaysOn) return 'עונה בכל שעה';
  if (windows.isEmpty) return 'אין שעות פעילות';
  String dayHours(int d) {
    final mine = windows.where((w) => w.day == d).toList()..sort((a, b) => a.start.compareTo(b.start));
    return mine.map((w) => '${w.start}–${w.end}').join(', ');
  }

  final parts = <String>[];
  var d = 0;
  while (d < 7) {
    final hours = dayHours(d);
    var last = d;
    while (last + 1 < 7 && dayHours(last + 1) == hours) {
      last++;
    }
    if (hours.isNotEmpty) {
      final days = last == d ? _dayLetters[d] : '${_dayLetters[d]}–${_dayLetters[last]}';
      parts.add('$days $hours');
    }
    d = last + 1;
  }
  return parts.join(' · ');
}

/// Whether the bot answers right now, in words: "עונה עכשיו, עד 21:00" or "חוזר ביום ראשון ב-09:00". [answering] is
/// null when the bot is off.
({String label, bool? answering}) botNow(CustomerBotSettings bot, DateTime now) {
  if (bot.level == BotLevel.off) return (label: 'כבוי', answering: null);
  if (bot.scheduleMode == BotScheduleMode.alwaysOn) return (label: 'עונה בכל שעה', answering: true);
  final today = now.weekday % 7;
  final hm = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  for (final w in bot.activeHours) {
    if (w.day == today && w.start.compareTo(hm) <= 0 && hm.compareTo(w.end) < 0) {
      return (label: 'עונה עכשיו, עד ${w.end}', answering: true);
    }
  }
  for (var ahead = 0; ahead < 8; ahead++) {
    final day = (today + ahead) % 7;
    final next = bot.activeHours.where((w) => w.day == day && (ahead > 0 || w.start.compareTo(hm) > 0)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    if (next.isNotEmpty) {
      final when = ahead == 0 ? 'היום' : ahead == 1 ? 'מחר' : 'ביום ${dayName(day).replaceFirst('יום ', '')}';
      return (label: 'שותק עכשיו, חוזר $when ב-${next.first.start}', answering: false);
    }
  }
  return (label: 'אין שעות פעילות', answering: false);
}
