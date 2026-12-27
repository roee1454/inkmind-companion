import '../../../core/errors/app_error.dart';
import '../../../ui/format.dart';
import '../../calendar/logic/calendar_format.dart' show calMonths;
import '../data/cost_models.dart';

/// The words of the costs page. The server sends every figure; these only put them into Hebrew.

const servicesTitle = 'על מה משלמים';
const refreshNow = 'משיכת נתונים עכשיו';
const offlineNotice = 'אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.';
const loadFailedTitle = 'לא הצלחנו לטעון את העלויות';
const nothingFetchedYet = 'הנתונים עוד לא נמשכו. הם יופיעו כאן אחרי המשיכה הראשונה.';

/// Why the figures of a service are an estimate, or null when they come from its bill.
String? estimateNote(ProviderCost p) => switch (p.provider) {
  _ when !p.estimated => null,
  CostProvider.google => 'הערכה: גוגל לא מאפשרת למשוך את החיוב, אז המחיר מחושב מהשימוש של הבוט.',
  CostProvider.whatsapp => null,
  CostProvider.groq => 'הערכה: ל-Groq אין נתוני חיוב, אז המספרים מחושבים מאורך ההקלטות.',
};

String loadFailedText(Object error) => error is AppError && error.code == AppError.network.code
    ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
    : 'יש בעיה בחיבור לשרת. נסו שוב.';

String providerName(CostProvider p) => switch (p) {
  CostProvider.google => 'Google Gemini',
  CostProvider.whatsapp => 'WhatsApp',
  CostProvider.groq => 'Groq',
};

String providerAsset(CostProvider p) => switch (p) {
  CostProvider.google => 'assets/brands/gemini.svg',
  CostProvider.whatsapp => 'assets/brands/whatsapp.svg',
  CostProvider.groq => 'assets/brands/groq.svg',
};

/// "400 ₪"; the symbol after the number, as everywhere in the app's amounts.
String money(num v, {String currency = 'ILS'}) => '${formatAmount(v.round())} ${currencySymbol(currency)}';

String currencySymbol(String c) => switch (c) {
  'ILS' => '₪',
  'USD' => r'$',
  'EUR' => '€',
  _ => c,
};

DateTime monthDate(String month) => DateTime(int.parse(month.substring(0, 4)), int.parse(month.substring(5, 7)));

/// "דצמבר 2026".
String monthLabel(String month) {
  final d = monthDate(month);
  return '${calMonths[d.month - 1]} ${d.year}';
}

String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// The months the picker offers: this one and the eleven before it, newest first.
List<String> pickableMonths(DateTime now) => [for (var i = 0; i < 12; i++) monthKey(DateTime(now.year, now.month - i))];

/// "29 בדצמבר".
String dayMonth(DateTime d) => '${d.day} ב${calMonths[d.month - 1]}';

/// The card's heading: "דצמבר עד היום" while it runs, "נובמבר 2026" after.
String periodTitle(CostsMonth m) => m.running ? '${calMonths[monthDate(m.month).month - 1]} עד היום' : monthLabel(m.month);

/// "640 מתוך 1,000 הודעות".
String allowanceValue(CostAllowance a) {
  final unit = switch (a.unit) {
    AllowanceUnit.messages => 'הודעות',
    AllowanceUnit.seconds => 'שניות',
    AllowanceUnit.requests => 'בקשות',
  };
  return '${formatAmount(a.used)} מתוך ${formatAmount(a.limit)} $unit';
}

/// "3.363 ₪" for one dollar: rates are read to the third decimal, as the Bank of Israel publishes them.
String rateValue(double v, String currency) =>
    '${v.toStringAsFixed(3).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '')} ${currencySymbol(currency)}';

/// "דולר = 3.363 ₪ · בנק ישראל, 17.12": which rate converted the page, and from where.
String rateLine(ExchangeRate r, String currency, {required bool auto}) {
  final value = 'דולר = ${rateValue(r.value, currency)}';
  final d = r.date;
  final day = d == null ? '' : ', ${d.day}.${d.month}';
  return switch (r.source) {
    RateSource.boi => '$value · בנק ישראל$day',
    RateSource.ecb => '$value · הבנק המרכזי האירופי$day',
    RateSource.manual => auto ? '$value · השער השמור (השער היומי לא נמשך)' : '$value · שער ידני',
  };
}

/// "דולר = 3.363 ₪ (17.12)" after a sentence that has just named the Bank of Israel. Another source says its name.
String rateNow(ExchangeRate r, String currency) => r.source == RateSource.boi && r.date != null
    ? 'דולר = ${rateValue(r.value, currency)} (${r.date!.day}.${r.date!.month})'
    : rateLine(r, currency, auto: true);

/// The name people use for a service: what it does for the studio, not who bills for it.
String serviceName(CostProvider p) => switch (p) {
  CostProvider.google => 'הבוט',
  CostProvider.whatsapp => 'הודעות וואטסאפ',
  CostProvider.groq => 'תמלול הקלטות',
};

/// What the service is for, under its name.
String serviceWhat(CostProvider p) => switch (p) {
  CostProvider.google => 'עונה ללקוחות',
  CostProvider.whatsapp => 'תזכורות ואישורים',
  CostProvider.groq => 'הקלטות של לקוחות',
};

/// Who sends the bill, at the foot of a service's details.
String serviceBiller(CostProvider p) => switch (p) {
  CostProvider.google => 'מחויב על ידי Google (Gemini) ו-Anthropic (Claude)',
  CostProvider.whatsapp => 'מחויב על ידי Meta (WhatsApp)',
  CostProvider.groq => 'מתומלל על ידי Groq',
};

/// How loud a line of the page is.
enum CostTone { quiet, ok, warn, over }

/// The one sentence under the month's total: where the month is heading against the budget. Null when there is nothing
/// to say (a month that has ended without a budget).
(String, CostTone)? monthStatus(CostsMonth m) {
  final t = m.total;
  final budget = t.budget;
  String cash(int v) => money(v, currency: m.currency);
  if (budget == null || budget <= 0) {
    return m.running ? ('בקצב הזה החודש ייגמר בכ-${cash(t.forecast)}.', CostTone.quiet) : null;
  }
  if (t.amount > budget) {
    return m.running
        ? ('החודש כבר עבר את התקציב ב-${cash(t.amount - budget)}.', CostTone.over)
        : ('החודש נגמר ${cash(t.amount - budget)} מעל התקציב.', CostTone.over);
  }
  if (!m.running) return ('החודש נגמר בתוך התקציב.', CostTone.ok);
  if (t.forecast > budget) {
    return ('בקצב הזה החודש ייגמר בכ-${cash(t.forecast)}, ${cash(t.forecast - budget)} יותר מהתקציב.', CostTone.warn);
  }
  return ('בקצב הזה החודש ייגמר בכ-${cash(t.forecast)}, בתוך התקציב.', CostTone.ok);
}

/// The short word under a service's amount in its row, or null when the amount says it all.
(String, CostTone)? serviceCaption(ProviderCost p, {String currency = 'ILS'}) {
  switch (p.status) {
    case ProviderStatus.notConfigured:
      return ('לא מחובר', CostTone.quiet);
    case ProviderStatus.pending:
      return ('אין נתונים עדיין', CostTone.quiet);
    case ProviderStatus.failed:
      return (p.hasFigures ? 'לא התעדכן' : 'לא נטען', CostTone.over);
    case ProviderStatus.ok:
      break;
  }
  final budget = p.budget;
  if (p.budgetState == BudgetState.over && budget != null) return ('עבר ב-${money(p.amount - budget, currency: currency)}', CostTone.over);
  if (p.provider == CostProvider.groq && p.allowances.any((a) => a.state == AllowanceState.over)) return ('מעל המגבלה', CostTone.over);
  if (p.budgetState == BudgetState.warn) return ('קרוב לתקציב', CostTone.warn);
  if (isFree(p)) return ('בתוכנית החינמית', CostTone.quiet);
  if (budget != null) return ('מתוך ${money(budget, currency: currency)}', CostTone.quiet);
  return null;
}

/// A service that costs nothing this month because it runs on a free plan (Groq's).
bool isFree(ProviderCost p) => p.provider == CostProvider.groq && p.amount == 0 && p.hasFigures;

/// The same on a computer, where the budget and the way to it are drawn beside the words: only what those do not say. The
/// day a service will pass its budget is said here too, so that most days nothing has to be opened.
(String, CostTone)? serviceNote(ProviderCost p, {required bool running, String currency = 'ILS'}) {
  if (p.status != ProviderStatus.ok) return serviceCaption(p, currency: currency);
  final budget = p.budget;
  if (budget != null && p.amount > budget) return ('עבר ב-${money(p.amount - budget, currency: currency)}', CostTone.over);
  if (p.allowances.any((a) => a.unit != AllowanceUnit.messages && a.state == AllowanceState.over)) return ('מעל המגבלה', CostTone.over);
  if (running && p.projectedOverOn != null) return ('יעבור בערך ב-${dayMonth(p.projectedOverOn!)}', CostTone.warn);
  if (budget != null && p.amount >= budget * 0.8) return ('קרוב לתקציב', CostTone.warn);
  if (isFree(p)) return ('בתוכנית החינמית', CostTone.quiet);
  return null;
}

/// Why a service that is not connected has nothing to show.
String notConnectedText(CostProvider p) => switch (p) {
  CostProvider.google => 'הבוט לא פעיל בשרת (אין מפתח Gemini), אז אין שימוש להציג.',
  CostProvider.whatsapp => 'וואטסאפ לא מחובר, אז אין הודעות לחייב.',
  CostProvider.groq => 'תמלול ההקלטות לא פעיל בשרת (אין מפתח Groq), אז אין שימוש להציג.',
};

/// What went wrong with the last fetch, and that older figures are shown when they are.
String fetchFailedText(ProviderCost p) => p.hasFigures
    ? '${p.errorMessage ?? 'המשיכה האחרונה נכשלה.'} מוצגים המספרים האחרונים שנמשכו.'
    : p.errorMessage ?? 'המשיכה נכשלה.';

/// The parts of a service's bill that were used this month.
List<CostLine> billLines(ProviderCost p) => [
  for (final l in p.lines)
    if (l.amount != null) l,
];

/// The words that stand for a part that rounds to nothing, or null when it has an amount to show. A model of the bot is
/// never free, only cheap.
(String, CostTone)? nothingText(ProviderCost p, CostLine l, {String currency = 'ILS'}) => l.amount != 0
    ? null
    : p.provider == CostProvider.google
    ? ('פחות מ-${money(1, currency: currency)}', CostTone.quiet)
    : ('חינם', CostTone.ok);

/// The quiet line under a part of the bill: for the free WhatsApp messages, how many of them are used.
String? billDetail(ProviderCost p, CostLine l) {
  final free = p.allowances.where((a) => a.unit == AllowanceUnit.messages).firstOrNull;
  return l.key == 'service' && free != null ? freeUseLine(free) : l.detail;
}

/// Today's share of the free transcription.
CostAllowance? todayAllowance(ProviderCost p) => p.allowances.where((a) => a.key == 'audio_day').firstOrNull;

/// The other limits, once the use comes close to them.
List<CostAllowance> tightAllowances(ProviderCost p) => [
  for (final a in p.allowances)
    if (a.key != 'audio_day' && a.unit != AllowanceUnit.messages && a.state != AllowanceState.ok) a,
];

/// The first sentence of a service's details: how it stands against its budget.
(String, CostTone)? serviceBudgetLine(ProviderCost p, {required bool running, String currency = 'ILS'}) {
  final budget = p.budget;
  if (budget == null || !p.hasFigures) return null;
  if (p.amount > budget) {
    final over = money(p.amount - budget, currency: currency);
    return (p.overSince == null ? 'עבר את התקציב ב-$over.' : 'עבר את התקציב ב-$over, מאז ${dayMonth(p.overSince!)}.', CostTone.over);
  }
  if (running && p.projectedOverOn != null) {
    return ('בקצב הזה יעבור את התקציב בערך ב-${dayMonth(p.projectedOverOn!)}.', CostTone.warn);
  }
  return ('נשארו ${money(budget - p.amount, currency: currency)} מהתקציב.', CostTone.ok);
}

/// A category of a bill in words people use. The server's labels name the vendor's terms ("Utility", tokens); the keys
/// say what the messages are for the studio. An unknown key keeps the server's label.
String plainLineLabel(CostLine l) => switch (l.key) {
  'service' => 'תשובות ללקוחות',
  'utility' => 'תזכורות ואישורי תור',
  'marketing' => 'הודעות שיווק',
  'voice_notes' => 'הקלטות שתומללו החודש',
  _ => l.label,
};

/// "860 מתוך 1,000 החינמיות" for the free WhatsApp messages; "27 מתוך 120 דקות בחינם" for a day of Groq audio.
String freeUseLine(CostAllowance a) => switch (a.unit) {
  AllowanceUnit.messages =>
    a.used > a.limit ? 'עברו את ${formatAmount(a.limit)} החינמיות' : '${formatAmount(a.used)} מתוך ${formatAmount(a.limit)} החינמיות',
  AllowanceUnit.seconds => '${(a.used / 60).round()} מתוך ${(a.limit / 60).round()} דקות בחינם',
  AllowanceUnit.requests => '${formatAmount(a.used)} מתוך ${formatAmount(a.limit)} בקשות',
};

/// "המספרים מתעדכנים כל שעה. דולר = 3.363 ₪ (בנק ישראל)."
String footLine(CostsMonth m) {
  final r = m.exchangeRate;
  final rate = r == null
      ? ''
      : ' מה שמחויב בדולרים מוצג בשקלים, דולר = ${rateValue(r.value, m.currency)}${switch (r.source) {
          RateSource.boi => ' (בנק ישראל)',
          RateSource.ecb => ' (הבנק המרכזי האירופי)',
          RateSource.manual => '',
        }}.';
  return 'המספרים מתעדכנים כל שעה.$rate';
}
