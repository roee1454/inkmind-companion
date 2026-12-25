import 'settings_models.dart' show WireValue;

/// How free the new engine is: silent, replies wait as drafts for staff, or replies are sent.
enum BotLevel implements WireValue {
  off('off'),
  supervised('supervised'),
  free('free');

  const BotLevel(this.wire);
  @override
  final String wire;
}

enum BotScheduleMode implements WireValue {
  alwaysOn('always_on'),
  customHours('custom_hours');

  const BotScheduleMode(this.wire);
  @override
  final String wire;
}

/// One window of the bot's hours: a weekday (0 is Sunday) and `HH:MM` times.
class BotWindow {
  const BotWindow({required this.day, required this.start, required this.end});

  final int day;
  final String start;
  final String end;

  Map<String, Object?> toJson() => {'day': day, 'start': start, 'end': end};

  @override
  bool operator ==(Object other) =>
      other is BotWindow &&
      other.day == day &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(day, start, end);
}

/// The fixed texts the bot sends, by the server's key, in the order the screen lists them.
enum BotTextKey {
  slotConfirmation(
    'slotConfirmation',
    'אישור מועד',
    'נשלח כשהבוט מוודא עם הלקוח את המועד שנבחר.',
    ['kind', 'artist', 'weekday', 'date', 'time'],
  ),
  depositNotice(
    'depositNotice',
    'הודעה על מקדמה',
    'נשלח לפני שהלקוח מתבקש לשלם מקדמה.',
    ['deposit'],
  ),
  healthFormRequest(
    'healthFormRequest',
    'בקשת הצהרת בריאות',
    'נשלח אחרי ששוריין מועד, עם הקישור לטופס.',
    ['link'],
  ),
  paymentDetails(
    'paymentDetails',
    'פרטי תשלום',
    'נשלח כשהלקוח צריך לשלם את המקדמה.',
    ['deposit', 'paymentInstructions'],
  ),
  bookingConfirmed('bookingConfirmed', 'התור נקבע', 'נשלח כשהתור אושר סופית.', [
    'kind',
    'artist',
    'weekday',
    'date',
    'time',
  ]),
  arrivalInfo(
    'arrivalInfo',
    'איך מגיעים',
    'נשלח יחד עם "התור נקבע": כתובת וחניה. ריק: לא נשלח.',
    [],
    optional: true,
  ),
  tattooPreparation(
    'tattooPreparation',
    'הכנה לקעקוע',
    'נשלח אחרי "התור נקבע", רק כשנקבע קעקוע או טאץ׳-אפ. ריק: לא נשלח.',
    [],
    optional: true,
  ),
  holdReminder('holdReminder', 'תזכורת לשריון', 'נשלח לפני שהשריון פג.', [
    'weekday',
    'date',
    'hoursLeft',
  ]),
  holdExpired('holdExpired', 'השריון פג', 'נשלח כשהמועד המשוריין שוחרר.', [
    'weekday',
    'date',
  ]),
  appointmentReminder('appointmentReminder', 'תזכורת לתור', 'נשלח לפני התור.', [
    'weekday',
    'date',
    'time',
    'artist',
  ]),
  studioCancelled(
    'studioCancelled',
    'הסטודיו ביטל את התור',
    'נשלח כשהצוות מבטל תור מהאפליקציה. אפשר לערוך אותו לפני השליחה, ואחריו מוצעים מועדים חלופיים.',
    ['weekday', 'date', 'time', 'artist'],
  ),
  staffHoldAck(
    'staffHoldAck',
    'ההודעה אצל הצוות',
    'נשלח כשהבוט מעביר לצוות, וכשהלקוח כותב לפני שמישהו מהצוות ענה.',
    [],
  );

  const BotTextKey(this.key, this.label, this.when, this.placeholders, {this.optional = false});

  final String key;
  final String label;

  /// When the customer gets it.
  final String when;

  /// The `{names}` the server fills in this text. Any other name is dropped from what the customer sees.
  final List<String> placeholders;

  /// May be left empty: the bot then says nothing there.
  final bool optional;
}

/// What each `{placeholder}` stands for, in the words the screen shows beside it.
const botPlaceholderMeaning = {
  'kind': 'סוג הפגישה',
  'artist': 'שם האמן/ית',
  'weekday': 'יום בשבוע',
  'date': 'התאריך',
  'time': 'השעה',
  'deposit': 'סכום המקדמה',
  'link': 'קישור לטופס',
  'paymentInstructions': 'הוראות התשלום',
  'hoursLeft': 'שעות שנשארו',
};

/// The most characters the studio's own context may hold (the server's limit).
const botContextMax = 4000;

/// The settings of the new bot engine (`/v1/settings/customer-bot`).
class CustomerBotSettings {
  const CustomerBotSettings({
    required this.level,
    required this.scheduleMode,
    required this.activeHours,
    required this.staffApprovalBeforeHold,
    required this.bookingHorizonDays,
    required this.holdHours,
    required this.holdReminderHours,
    required this.requestNudgeHours,
    required this.requestAbandonHours,
    required this.waitlistOfferMinutes,
    required this.waitlistExpiryDays,
    required this.staffIdleReminderHours,
    required this.proofReviewReminderHours,
    this.parkUnknownQuestions = false,
    this.parkedQuestionReminderHours = 2,
    this.parkedQuestionEscalateHours = 6,
    required this.depositConsultation,
    this.studioContext = '',
    required this.texts,
  });

  final BotLevel level;
  final BotScheduleMode scheduleMode;
  final List<BotWindow> activeHours;
  final bool staffApprovalBeforeHold;
  final int bookingHorizonDays;
  final int holdHours;
  final List<int> holdReminderHours;
  final int requestNudgeHours;
  final int requestAbandonHours;
  final int waitlistOfferMinutes;
  final int waitlistExpiryDays;
  final int staffIdleReminderHours;
  final int proofReviewReminderHours;

  /// A question the bot cannot answer is parked for staff and the bot keeps booking (BC-087); off hands the whole
  /// conversation to staff, as before.
  final bool parkUnknownQuestions;

  /// Bot hours until staff are reminded of a parked question, and until it escalates.
  final int parkedQuestionReminderHours;
  final int parkedQuestionEscalateHours;

  /// Shekels; null means no deposit for a consultation. A tattoo has no amount here: the artist sets it for each job, in
  /// the estimate.
  final int? depositConsultation;

  /// What the studio wrote about itself for the bot, in its own words; empty when it wrote nothing. The bot reads it
  /// before every reply as information, never as orders.
  final String studioContext;

  /// By [BotTextKey.key].
  final Map<String, String> texts;

  /// The bot answers customers at all.
  bool get isOn => level != BotLevel.off;
}
