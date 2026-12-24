import '../../../ui/ui.dart';
import '../data/customer_models.dart';

/// One or two letters for the avatar: first letters of the first and last word. A phone number has none.
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty || RegExp(r'^[\d+\-\s()]+$').hasMatch(name.trim())) return '';
  String first(String s) => String.fromCharCode(s.runes.first);
  return parts.length == 1 ? first(parts.first) : first(parts.first) + first(parts.last);
}

/// The server keeps E.164 (`+972501234567`); people read `050-123-4567`. Anything else is shown as is.
String phoneDisplay(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  final local = digits.startsWith('972') && digits.length == 12 ? '0${digits.substring(3)}' : digits;
  if (local.length == 10 && local.startsWith('0')) return '${local.substring(0, 3)}-${local.substring(3, 6)}-${local.substring(6)}';
  return phone;
}

/// What "share" hands to another app: the name, when there is one, and the phone.
(String title, String text) customerToShare(Customer c) {
  final phone = phoneDisplay(c.phone);
  return c.hasName ? (c.displayName, '${c.displayName}\n$phone') : (phone, phone);
}

String lifecycleLabel(Lifecycle l) => switch (l) {
  Lifecycle.lead => 'ליד',
  Lifecycle.prospect => 'פוטנציאלי',
  Lifecycle.client => 'לקוח',
  Lifecycle.returning => 'לקוח חוזר',
  Lifecycle.dormant => 'רדום',
};

StatusTone lifecycleTone(Lifecycle l) => switch (l) {
  Lifecycle.lead => StatusTone.neutral,
  Lifecycle.prospect => StatusTone.info,
  Lifecycle.client || Lifecycle.returning => StatusTone.success,
  Lifecycle.dormant => StatusTone.warning,
};

/// Where the health declaration stands. Answers without a signature are a form staff still have to approve: something in
/// it needs a look.
(String, StatusTone) healthState(Customer c) => c.healthSigned
    ? ('חתומה', StatusTone.success)
    : c.healthAnswers.isNotEmpty
    ? ('מחכה לאישור הצוות', StatusTone.warning)
    : ('לא נחתמה', StatusTone.neutral);

/// What each lifecycle means, for the empty state of a filter.
String lifecycleEmptyTitle(Lifecycle l) => switch (l) {
  Lifecycle.lead => 'אין לידים',
  Lifecycle.prospect => 'אין לקוחות פוטנציאליים',
  Lifecycle.client => 'אין לקוחות',
  Lifecycle.returning => 'אין לקוחות חוזרים',
  Lifecycle.dormant => 'אין לקוחות רדומים',
};

/// The values the bot writes into `source`. Anything else is shown as typed.
const sourceLabels = <String, String>{
  'whatsapp': 'וואטסאפ',
  'instagram': 'אינסטגרם',
  'tiktok': 'טיקטוק',
  'facebook': 'פייסבוק',
  'google': 'גוגל',
  'website': 'אתר',
  'referral': 'הפניה',
  'walk-in': 'הגעה ישירה',
  'unknown': 'לא ידוע',
};

String? sourceLabel(String? source) {
  final s = source?.trim();
  if (s == null || s.isEmpty) return null;
  return sourceLabels[s.toLowerCase()] ?? s;
}

String stageLabel(String stage) => switch (stage) {
  'inquiry' => 'פנייה',
  'consultation_scheduled' => 'ייעוץ נקבע',
  'consultation_done' => 'ייעוץ בוצע',
  'quoted' => 'הצעת מחיר',
  'booked' => 'תור נקבע',
  'in_progress' => 'בעבודה',
  'completed' => 'הושלם',
  'lost' => 'אבד',
  _ => stage,
};

StatusTone stageTone(String stage) => switch (stage) {
  'consultation_scheduled' || 'consultation_done' || 'quoted' => StatusTone.info,
  'booked' || 'in_progress' => StatusTone.success,
  'lost' => StatusTone.danger,
  _ => StatusTone.neutral,
};

String lostReasonLabel(String? reason) => switch (reason) {
  'price' => 'המחיר היה גבוה מדי',
  'no_response' => 'הלקוח הפסיק להגיב',
  'chose_other_studio' => 'בחר סטודיו אחר',
  'customer_cancelled' => 'הלקוח ביטל',
  'no_show' => 'הלקוח לא הגיע',
  _ => 'סיבה אחרת',
};

String paymentKindLabel(String kind) => switch (kind) {
  'deposit' => 'מקדמה',
  'refund' => 'החזר',
  _ => 'תשלום',
};

String paymentMethodLabel(String method) => switch (method) {
  'bit' => 'ביט',
  'paybox' => 'פייבוקס',
  'cash' => 'מזומן',
  'credit_card' => 'כרטיס אשראי',
  'bank_transfer' => 'העברה בנקאית',
  _ => 'אחר',
};

String paymentStatusLabel(String status) => switch (status) {
  'pending_verification' => 'ממתין לאימות',
  'verified' => 'אומת',
  'rejected' => 'נדחה',
  'voided' => 'בוטל',
  _ => status,
};

StatusTone paymentStatusTone(String status) => switch (status) {
  'pending_verification' => StatusTone.warning,
  'verified' => StatusTone.success,
  'rejected' => StatusTone.danger,
  _ => StatusTone.neutral,
};

/// `14.03.2025`
String dateText(DateTime d) {
  final l = d.toLocal();
  return '${_two(l.day)}.${_two(l.month)}.${l.year}';
}

/// "סומן ב־14.03.2026 על ידי דנה": when a customer went on the blacklist and who put them there.
String blacklistByLine(CustomerBlacklist mark) {
  final since = mark.since;
  final who = mark.byBot ? 'הבוט' : mark.staffName;
  return [
    since == null ? 'סומן' : 'סומן ב־${dateText(since)}',
    if (who != null && who.trim().isNotEmpty) 'על ידי $who',
  ].join(' ');
}

/// `14.03`
String dayMonth(DateTime d) {
  final l = d.toLocal();
  return '${_two(l.day)}.${_two(l.month)}';
}

/// `03.2025`
String monthYear(DateTime d) {
  final l = d.toLocal();
  return '${_two(l.month)}.${l.year}';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Whole shekels with thousands separators: `1,250`.
String shekels(int n) {
  final s = n.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
    out.write(s[i]);
  }
  return n < 0 ? '-$out' : out.toString();
}

/// `₪1,800–2,400`, `₪1,800` or null when nothing was quoted.
String? quoteText(int? min, int? max) {
  if (min == null && max == null) return null;
  if (min == null || max == null || min == max) return '₪${shekels((min ?? max)!)}';
  return '₪${shekels(min)}–${shekels(max)}';
}

/// `2 מתוך 4 מפגשים · תור הבא 14.12`
String projectMeta(CustomerProject p) {
  final parts = <String>[];
  if (p.stage == 'lost') {
    parts.add(lostReasonLabel(p.lostReason));
  } else if (p.estimatedSessions != null && p.estimatedSessions! > 0) {
    parts.add('${p.sessionsDone} מתוך ${p.estimatedSessions} מפגשים');
  } else if (p.sessionsDone > 0) {
    parts.add(p.sessionsDone == 1 ? 'מפגש אחד' : '${p.sessionsDone} מפגשים');
  }
  if (p.nextAppointmentAt != null && p.stage != 'lost' && p.stage != 'completed') {
    parts.add('תור הבא ${dayMonth(p.nextAppointmentAt!)}');
  } else if (p.stage == 'completed' && p.lastSessionAt != null) {
    parts.add('אחרון ${monthYear(p.lastSessionAt!)}');
  }
  return parts.join(' · ');
}
