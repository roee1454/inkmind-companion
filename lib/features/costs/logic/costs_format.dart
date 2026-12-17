import '../../../ui/format.dart';
import '../../calendar/logic/calendar_format.dart' show calMonths, hhmm;
import '../data/cost_models.dart';

/// The words of the costs page. The server sends every figure; these only put them into Hebrew.

String providerName(CostProvider p) => switch (p) {
  CostProvider.claude => 'Claude',
  CostProvider.whatsapp => 'WhatsApp',
  CostProvider.groq => 'Groq',
};

/// Who bills, under the name.
String providerVendor(CostProvider p) => switch (p) {
  CostProvider.claude => 'Anthropic',
  CostProvider.whatsapp => 'Meta',
  CostProvider.groq => 'תמלול הודעות קוליות',
};

String providerAsset(CostProvider p) => switch (p) {
  CostProvider.claude => 'assets/brands/claude.svg',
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

/// "17 בדצמבר" for day 17 of the month.
String dayOfMonth(String month, int day) {
  final d = monthDate(month);
  return '$day ב${calMonths[d.month - 1]}';
}

/// The card's heading: "דצמבר עד היום" while it runs, "נובמבר 2026" after.
String periodTitle(CostsMonth m) => m.running ? '${calMonths[monthDate(m.month).month - 1]} עד היום' : monthLabel(m.month);

/// "לפני 12 דק׳", "לפני 3 שעות", "ב-17.12, 21:00".
String syncedLabel(DateTime at, DateTime now) {
  final d = now.difference(at);
  if (d.inMinutes < 1) return 'עכשיו';
  if (d.inMinutes < 60) return 'לפני ${d.inMinutes} דק׳';
  if (d.inHours < 24) return d.inHours == 1 ? 'לפני שעה' : 'לפני ${d.inHours} שעות';
  final l = at.toLocal();
  return 'ב-${l.day}.${l.month}, ${hhmm(l)}';
}

/// "נכון ל-19:30" today, "נכון ל-16.12" before.
String asOfLabel(DateTime at, DateTime now) {
  final l = at.toLocal();
  final n = now.toLocal();
  final sameDay = l.year == n.year && l.month == n.month && l.day == n.day;
  return sameDay ? 'נכון ל-${hhmm(l)}' : 'נכון ל-${l.day}.${l.month}';
}

/// The badge of a budget, or null when there is nothing to say.
(String, bool)? budgetBadge(BudgetState s, {bool total = false}) => switch (s) {
  BudgetState.over => ('חרג מהתקציב', true),
  BudgetState.warn => (total ? 'צפוי לחרוג מהתקציב' : 'צפוי לחרוג', false),
  _ => null,
};

/// The line under the total: against the previous month up to the same day.
String? trendLine(CostsMonth m) {
  final prev = m.total.previousToDate;
  final today = m.today;
  if (prev == null || today == null || prev <= 0) return null;
  final previousMonth = DateTime(monthDate(m.month).year, monthDate(m.month).month - 1);
  final upTo = '$today ב${calMonths[previousMonth.month - 1]}';
  final pct = ((m.total.amount - prev) / prev * 100).round();
  if (pct == 0) return 'כמו עד $upTo';
  return pct > 0 ? '$pct% יותר מאשר עד $upTo' : '${-pct}% פחות מאשר עד $upTo';
}

/// Under a budget meter, at the start: what happened or will.
String? budgetCaption(ProviderCost p, {String currency = 'ILS'}) {
  final budget = p.budget;
  if (budget == null) return null;
  if (p.budgetState == BudgetState.over) {
    final over = money(p.amount - budget, currency: currency);
    return p.overSince == null ? '$over מעל התקציב' : '$over מעל התקציב, מאז ${dayMonth(p.overSince!)}';
  }
  if (p.projectedOverOn != null) return 'בקצב הזה: חריגה ב-${dayMonth(p.projectedOverOn!)}';
  return null;
}

/// Under a budget meter, at the end: what is left, or the forecast.
String? budgetCaptionEnd(ProviderCost p, {required bool running, String currency = 'ILS'}) {
  final budget = p.budget;
  if (budget == null) return null;
  if (p.amount > budget) return running ? 'תחזית ${money(p.forecast, currency: currency)}' : null;
  return 'נשארו ${money(budget - p.amount, currency: currency)}';
}

/// "640 מתוך 1,000 הודעות".
String allowanceValue(CostAllowance a) {
  final unit = switch (a.unit) {
    AllowanceUnit.messages => 'הודעות',
    AllowanceUnit.seconds => 'שניות',
    AllowanceUnit.requests => 'בקשות',
  };
  return '${formatAmount(a.used)} מתוך ${formatAmount(a.limit)} $unit';
}

/// Under an allowance meter, at the start.
String allowanceCaption(CostAllowance a) {
  if (a.used > a.limit) {
    return a.unit == AllowanceUnit.messages ? 'כל הודעת שירות נוספת מחויבת' : 'מעל המגבלה: בקשות נדחות עד שהחלון מתפנה';
  }
  final left = a.limit - a.used;
  return switch (a.unit) {
    AllowanceUnit.messages => 'נשארו ${formatAmount(left)} בחינם',
    AllowanceUnit.seconds => '${(a.used * 100 / a.limit).round()}% מהמגבלה',
    AllowanceUnit.requests => 'נשארו ${formatAmount(left)}',
  };
}

/// Under an allowance meter, at the end: when it starts again.
String allowanceReset(CostAllowance a, DateTime now) {
  final at = a.resetsAt;
  if (at == null) return 'חלון מתגלגל של שעה';
  final local = at.toLocal();
  if (local.difference(now).inHours < 24 && local.hour == 0 && local.minute == 0) return 'מתאפס בחצות';
  if (local.difference(now).inHours < 24) return 'מתאפס ב-${hhmm(local)}';
  return 'מתחדש ב-${dayMonth(local)}';
}

/// What the attention strip says about one provider, or null when it needs nothing.
String? attentionOf(ProviderCost p) {
  final name = providerName(p.provider);
  if (p.status == ProviderStatus.failed) return '$name לא התעדכן';
  if (p.budgetState == BudgetState.over) return '$name חרג';
  if (p.allowances.any((a) => a.state == AllowanceState.over)) return '$name מעל המגבלה';
  if (p.projectedOverOn != null) return '$name יחרוג ב-${p.projectedOverOn!.day}.${p.projectedOverOn!.month}';
  if (p.allowances.any((a) => a.state == AllowanceState.warn)) return '$name קרוב למגבלה';
  return null;
}

/// Whether a provider's trouble is loud (danger) rather than a warning.
bool attentionIsDanger(ProviderCost p) =>
    p.status == ProviderStatus.failed ||
    p.budgetState == BudgetState.over ||
    p.allowances.any((a) => a.state == AllowanceState.over);

/// The line of a provider in the summary, under its name.
String providerStatusLine(ProviderCost p, DateTime now) => switch (p.status) {
  ProviderStatus.notConfigured => 'לא מחובר',
  ProviderStatus.pending => 'עוד לא נמשכו נתונים',
  ProviderStatus.failed => p.syncedAt == null ? 'המשיכה נכשלה' : asOfLabel(p.syncedAt!, now),
  ProviderStatus.ok =>
    p.provider == CostProvider.groq
        ? (p.amount == 0 && p.allowances.isNotEmpty ? 'תוכנית חינמית · הערכה' : 'הערכה')
        : p.budget == null
        ? 'בלי תקציב'
        : 'מתוך ${money(p.budget!)}',
};

/// "3,460 שנ׳" for seconds on the chart's scale; shekels elsewhere.
String secondsLabel(num v) => '${formatAmount(v.round())} שנ׳';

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
