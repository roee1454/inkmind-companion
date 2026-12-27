import '../../../ui/ui.dart' show AppGlyph, AppIcons, formatAmount;
import '../data/bot_card_models.dart';

String botCardKindLabel(BotCardKind k) => switch (k) {
  BotCardKind.estimate => 'הערכת מחיר',
  BotCardKind.approval => 'אישור מועד',
  BotCardKind.proof => 'אישור תשלום',
  BotCardKind.healthForm => 'הצהרת בריאות',
  BotCardKind.settlement => 'הסדרת מקדמה',
  BotCardKind.arrival => 'הגעה לתור',
};

/// What the card asks, in a line under its title.
String botCardQuestion(BotCardKind k) => switch (k) {
  BotCardKind.estimate => 'הלקוח מחכה להערכת מחיר וזמן.',
  BotCardKind.approval => 'הלקוח בחר מועד. לאשר אותו?',
  BotCardKind.proof => 'הלקוח שלח אישור תשלום מקדמה.',
  BotCardKind.healthForm => 'הלקוח מילא הצהרת בריאות ויש בה משהו לבדוק.',
  BotCardKind.settlement => 'התור לא התקיים ויש עליו מקדמה. מה עושים בה?',
  BotCardKind.arrival => 'עברה חצי שעה והלקוח לא כתב שהוא מאחר. הוא הגיע?',
};

String botAppointmentKindLabel(String? kind) => switch (kind) {
  'consultation' => 'פגישת ייעוץ',
  'session' => 'קעקוע',
  'touch_up' => 'טאצ׳אפ',
  _ => 'פגישה',
};

String botCardActionLabel(BotCardAction a, BotCardKind k) => switch (a) {
  BotCardAction.estimate => 'לשלוח הערכה',
  BotCardAction.needsConsultation => 'צריך ייעוץ קודם',
  BotCardAction.decline => 'לא לקחת את העבודה',
  BotCardAction.approve => k == BotCardKind.healthForm ? 'לאשר את ההצהרה' : 'לאשר',
  BotCardAction.proposeSlot => 'להציע מועד אחר',
  BotCardAction.reject => switch (k) {
    BotCardKind.approval => 'לדחות את המועד',
    BotCardKind.proof => 'התשלום לא תקין',
    _ => 'לדחות את ההצהרה',
  },
  BotCardAction.verify => 'לאשר תשלום',
  BotCardAction.unrelated => 'לא קשור לתשלום',
  BotCardAction.willTalk => 'אדבר איתו/ה',
  BotCardAction.refund => 'להחזיר את המקדמה',
  BotCardAction.forfeit => 'המקדמה לא מוחזרת',
  BotCardAction.credit => 'זיכוי לתור הבא',
  BotCardAction.arrived => 'הגיע',
  BotCardAction.noShow => 'לא הגיע',
};

/// The same in a word, for the ink under a pulled row.
String botCardActionWord(BotCardAction a) => switch (a) {
  BotCardAction.estimate => 'הערכה',
  BotCardAction.needsConsultation => 'ייעוץ',
  BotCardAction.decline || BotCardAction.reject => 'דחייה',
  BotCardAction.approve || BotCardAction.verify => 'אישור',
  BotCardAction.proposeSlot => 'מועד אחר',
  BotCardAction.unrelated => 'לא קשור',
  BotCardAction.willTalk => 'אדבר',
  BotCardAction.refund => 'החזר',
  BotCardAction.forfeit => 'בלי החזר',
  BotCardAction.credit => 'זיכוי',
  BotCardAction.arrived => 'הגיע',
  BotCardAction.noShow => 'לא הגיע',
};

AppGlyph botCardActionIcon(BotCardAction a) => switch (a) {
  BotCardAction.estimate => AppIcons.send,
  BotCardAction.needsConsultation || BotCardAction.willTalk => AppIcons.chat,
  BotCardAction.proposeSlot => AppIcons.clock,
  BotCardAction.refund => AppIcons.receipt,
  BotCardAction.credit => AppIcons.wallet,
  BotCardAction.approve || BotCardAction.verify || BotCardAction.arrived => AppIcons.check,
  BotCardAction.decline || BotCardAction.reject || BotCardAction.forfeit || BotCardAction.unrelated || BotCardAction.noShow => AppIcons.close,
};

String botRejectReasonLabel(BotRejectReason r) => switch (r) {
  BotRejectReason.artistUnavailable => 'האמן/ית לא זמין/ה במועד הזה',
  BotRejectReason.slotReserved => 'המועד כבר שמור',
  BotRejectReason.needsMoreTime => 'העבודה צריכה יותר זמן מהמועד הזה',
  BotRejectReason.other => 'סיבה אחרת (אכתוב ללקוח)',
};

/// "הרגע", "לפני 5 דקות", "לפני 3 שעות", "לפני יומיים".
String botCardSince(DateTime since, DateTime now) {
  final d = now.difference(since);
  if (d.inMinutes < 1) return 'הרגע';
  if (d.inMinutes < 60) return d.inMinutes == 1 ? 'לפני דקה' : 'לפני ${d.inMinutes} דקות';
  if (d.inHours < 24) return d.inHours == 1 ? 'לפני שעה' : 'לפני ${d.inHours} שעות';
  final days = d.inDays;
  return days == 1 ? 'לפני יום' : days == 2 ? 'לפני יומיים' : 'לפני $days ימים';
}

String botSizeLabel(Object? size) => switch (size) {
  'small' => 'קטן',
  'medium' => 'בינוני',
  'large' => 'גדול',
  num n => '${n % 1 == 0 ? n.toInt() : n} ס״מ',
  _ => '',
};

/// "₪800", "₪800 עד ₪1,200".
String botPriceLabel(int low, int high) => low == high ? '₪${formatAmount(low)}' : '₪${formatAmount(low)} עד ₪${formatAmount(high)}';

const _weekdays = ['שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת', 'ראשון'];

/// "יום שני · 15.12", in the device's time.
String botDayLabel(DateTime when) {
  final l = when.toLocal();
  return 'יום ${_weekdays[l.weekday - 1]} · ${l.day}.${l.month}';
}

/// "יום שני · 15.12 · 10:00" for a slot, in the device's time.
String botSlotLabel(DateTime when) {
  final l = when.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${botDayLabel(l)} · ${two(l.hour)}:${two(l.minute)}';
}
