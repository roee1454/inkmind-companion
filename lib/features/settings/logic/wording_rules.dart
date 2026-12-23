import '../data/template_wording_models.dart';

// The rules Meta's review applies to a template by machine, as the server checks them before it sends a wording
// (`wording.rules.ts`). Checked here too, so the editor says what is wrong while staff type; the server stays the judge.

const wordingMaxLength = 1024;

final _variable = RegExp(r'\{(\w+)\}');
final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// The text without what Meta refuses or ignores: tabs, runs of spaces, more than one empty line, space at the ends.
String tidyWording(String body) => body
    .replaceAll(RegExp(r'\r\n?'), '\n')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .replaceAll(RegExp(r' ?\n ?'), '\n')
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// The first rule the wording breaks, in words staff can act on; null when it may be sent.
String? wordingProblem(String raw, List<TemplateVariable> variables) {
  final body = tidyWording(raw);
  if (body.isEmpty) return 'הנוסח ריק.';
  if (body.contains('{{') || body.contains('}}')) {
    return 'משתנה נכתב בסוגריים מסולסלים בודדים, כמו {name}. מטא ממספרת אותם בעצמה.';
  }
  if (RegExp(r'[{}]').hasMatch(body.replaceAll(_variable, ''))) {
    return 'יש בנוסח סוגר מסולסל בלי משתנה. צריך למחוק אותו או להוסיף משתנה מהרשימה.';
  }

  final known = {for (final v in variables) v.key};
  final used = [for (final m in _variable.allMatches(body)) m.group(1)!];
  final unknown = used.where((k) => !known.contains(k)).firstOrNull;
  if (unknown != null) return 'המשתנה {$unknown} לא קיים בתבנית הזאת.';

  final fixed = body.split(_variable);
  if (used.isNotEmpty) {
    // A mark or an emoji is not enough for Meta: a word has to come before the first variable and after the last.
    if (!_word.hasMatch(fixed.first)) return 'מטא לא מאשרת נוסח שמתחיל במשתנה. צריך מילה לפניו, למשל "היי".';
    if (!_word.hasMatch(fixed.last)) return 'מטא לא מאשרת נוסח שמסתיים במשתנה. צריך לפחות מילה אחת אחריו.';
    if (fixed.sublist(1, fixed.length - 1).any((between) => !_word.hasMatch(between))) {
      return 'בין שני משתנים צריכה להיות לפחות מילה אחת.';
    }
  }

  final words = fixed.join(' ').split(RegExp(r'\s+')).where(_word.hasMatch).length;
  final needed = 2 * used.length + 1;
  if (used.isNotEmpty && words < needed) {
    return 'יש בנוסח ${used.length} משתנים, ומטא דורשת לפחות $needed מילים רגילות לצידם. כרגע יש $words.';
  }

  // Meta counts the text as it stores it, where each variable is a number in double braces.
  final order = used.toSet().toList();
  final sent = body.replaceAllMapped(_variable, (m) => '{{${order.indexOf(m.group(1)!) + 1}}}');
  if (sent.length > wordingMaxLength) return 'הנוסח ארוך מדי: עד $wordingMaxLength תווים.';
  return null;
}

const _salesWords = [
  'מבצע',
  'הנחה',
  'הטבה',
  'קופון',
  'במתנה',
  'חינם',
  'מחיר מיוחד',
  'רק היום',
  'הזדמנות',
  'מהרו',
  'sale',
  'discount',
  'offer',
  'promo',
  'coupon',
  'free',
  'deal',
];

/// A word that makes Meta file a template as marketing, when the wording has one. A hint only: Meta decides.
String? salesWordIn(String body) {
  final text = body.toLowerCase();
  for (final w in _salesWords) {
    final at = text.indexOf(w);
    if (at < 0) continue;
    // "free" inside "freely" or "מבצע" inside "מבצעים" still reads as a sale; a Latin word inside another does not.
    final latin = RegExp(r'^[a-z ]+$').hasMatch(w);
    if (!latin || RegExp('(^|[^a-z])${RegExp.escape(w)}([^a-z]|\$)').hasMatch(text)) return w;
  }
  return null;
}

/// A message as one line, for a row that shows only its start: the greeting alone says nothing about which it is.
String wordingLine(String text) => text.replaceAll(RegExp(r'\s*\n\s*'), ' ');

/// The wording with its variables filled from [values]; a variable without a value stays as written.
String fillWording(String body, Map<String, String> values) =>
    body.replaceAllMapped(_variable, (m) => values[m.group(1)] ?? m.group(0)!);
