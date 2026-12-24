import '../../../core/errors/app_error.dart';
import '../data/analytics_models.dart';

/// The words of the analytics page. The server counts; this only says the counts in plain Hebrew, and says "not enough
/// to know" instead of naming a winner on a handful of inquiries.

String periodLabel(AnalyticsPeriod p) => switch (p) {
  AnalyticsPeriod.days30 => '30 הימים האחרונים',
  AnalyticsPeriod.days90 => '90 הימים האחרונים',
  AnalyticsPeriod.days365 => 'השנה האחרונה',
};

const _sourceNames = <String, String>{
  'instagram': 'אינסטגרם',
  'tiktok': 'טיקטוק',
  'facebook': 'פייסבוק',
  'google': 'גוגל',
  'website': 'אתר הסטודיו',
  'referral': 'המלצה של חבר',
  'walk-in': 'עברו ליד הסטודיו',
  otherSource: 'מקור אחר',
  unknownSource: 'לא ידוע',
};

/// A source the app does not know yet (a newer server) reads as "other".
String sourceName(String source) => _sourceNames[source] ?? _sourceNames[otherSource]!;

/// The source after "הכי הרבה": where from.
const _fromSource = <String, String>{
  'instagram': 'מאינסטגרם',
  'tiktok': 'מטיקטוק',
  'facebook': 'מפייסבוק',
  'google': 'מגוגל',
  'website': 'מאתר הסטודיו',
  'referral': 'מהמלצות של חברים',
  'walk-in': 'ממי שעבר ליד הסטודיו',
};

const _stopNames = <String, String>{
  'no_request': 'כתבו ולא ביקשו לקבוע',
  'choosing': 'לא בחרו סוג תור או מקעקע',
  'details': 'עצרו באמצע תיאור הקעקוע',
  'choosing_slot': 'לא בחרו מועד',
  leftWaitingStop: 'עזבו בזמן שחיכו לסטודיו',
  'hold': 'שריינו מועד ולא השלימו את הקביעה',
  'cancelled': 'ביטלו לפני שהתור אושר',
  waitingStudioStop: 'מחכים לתשובה מהסטודיו',
  inProgressStop: 'עדיין בתהליך',
};

String stopName(String stop) => _stopNames[stop] ?? 'עצרו במקום אחר';

/// The stop after "עוצרים": where on the way.
const _stopWhere = <String, String>{
  'no_request': 'לפני שביקשו לקבוע',
  'choosing': 'בבחירת סוג התור או המקעקע',
  'details': 'באמצע תיאור הקעקוע',
  'choosing_slot': 'בבחירת המועד',
  leftWaitingStop: 'בזמן ההמתנה לסטודיו',
  'hold': 'אחרי ששריינו מועד',
  'cancelled': 'בביטול לפני אישור התור',
};

/// Whether the next move at this stop is the studio's: such a row is marked, because the studio can change it.
bool stopDependsOnStudio(String stop) => stop == waitingStudioStop || stop == leftWaitingStop;

const _styleNames = <String, String>{
  'fine_line': 'קו דק',
  'lettering': 'כיתוב',
  'realism': 'ריאליזם',
  'traditional': 'מסורתי',
  'blackwork': 'בלאקוורק',
  'geometric': 'גיאומטרי',
  'watercolor': 'צבעי מים',
  'anime': 'אנימה',
  'japanese': 'יפני',
  otherStyle: 'סגנון אחר',
  unspecifiedStyle: 'לא צוין',
};

String styleName(String style) => _styleNames[style] ?? _styleNames[otherStyle]!;

String artistName(ArtistCount a) => a.staffId == null ? 'בלי העדפה' : (a.name ?? 'מקעקע שכבר לא בצוות');

/// The name inside a sentence. One that is not in Hebrew keeps to itself, or the words and the number around it change sides.
String _artistInText(ArtistCount a) {
  final name = artistName(a);
  return RegExp(r'\p{L}', unicode: true).allMatches(name).any((m) => !RegExp(r'[\u0590-\u05FF]').hasMatch(m[0]!)) ? '\u2068$name\u2069' : name;
}

/// The steps of the short journey at the top of the page; without a report yet, their names over zeros.
List<(String, int)> journeySteps(InquiriesReport? r) => [
  ('פנו לסטודיו', r?.inquiries ?? 0),
  ('ביקשו לקבוע', r?.asked ?? 0),
  ('קיבלו הצעת מחיר', r?.quoted ?? 0),
  ('שריינו מועד', r?.reserved ?? 0),
  ('תור מאושר', r?.booked ?? 0),
];

/// The one sentence under the number of inquiries.
String heroSentence(InquiriesReport r) {
  if (r.inquiries == 0) return 'אף לקוח חדש לא כתב לסטודיו בתקופה הזו.';
  if (r.inquiries == 1) {
    if (r.booked > 0) return 'היא הפכה לתור.';
    return r.quoted > 0 ? 'היא קיבלה הצעת מחיר. עוד אין תור.' : 'היא עוד לא קיבלה הצעת מחיר.';
  }
  if (r.quoted == 0 && r.booked == 0) return 'אף אחת מהן עוד לא קיבלה הצעת מחיר או קבעה תור.';
  final quoted = switch (r.quoted) {
    0 => 'אף אחת מהן עוד לא קיבלה הצעת מחיר',
    1 => 'אחת מהן קיבלה הצעת מחיר',
    final n => '$n מהן קיבלו הצעת מחיר',
  };
  return switch (r.booked) {
    0 => '$quoted. עוד אין תורים.',
    1 => '$quoted, ואחת קבעה תור.',
    final n => '$quoted, ו-$n קבעו תור.',
  };
}

/// Said above the questions while there are too few inquiries to conclude anything.
String tooFewNotice(InquiriesReport r) {
  final count = r.inquiries == 1 ? 'פנייה אחת' : '${r.inquiries} פניות';
  return 'עוד מוקדם להסיק מסקנות. עם $count כל לקוח משנה את התמונה, והמספרים יתמלאו ככל שייכנסו פניות.';
}

/// The line about inquiries without a known source, beside the link to the tracked links.
String unknownSourceNote(int unknown) => switch (unknown) {
  0 => 'לכל הפניות יש מקור ידוע.',
  1 => 'לפנייה אחת אין מקור ידוע.',
  final n => 'ל-$n פניות אין מקור ידוע.',
};

const notEnoughToKnow = 'אין מספיק פניות כדי לדעת';

const questionsTitle = 'מה אפשר ללמוד מזה';
const whatIsAnInquiry = 'פנייה היא לקוח חדש שכתב לסטודיו בתקופה הזו. לקוחות הדגמה לא נספרים.';

const adminsOnlyTitle = 'המסך הזה פתוח למנהלים';
const adminsOnlyText = 'האנליטיקה של הסטודיו מוצגת לבעלים ולמנהלים בלבד.';
const offlineNotice = 'אין חיבור לשרת. מוצגים הנתונים האחרונים שנטענו.';
const loadFailedTitle = 'לא הצלחנו לטעון את האנליטיקה';

String loadFailedText(Object error) => error is AppError && error.code == AppError.network.code
    ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.'
    : 'יש בעיה בחיבור לשרת. נסו שוב.';

/// What will show here once customers write; over the [longest] period there is no longer one to try.
String noInquiriesText({required bool longest}) =>
    'כשלקוחות חדשים יכתבו לסטודיו, יופיע כאן מאיפה הם הגיעו, עד לאן התקדמו ואיפה עצרו.${longest ? '' : ' אפשר גם לבחור למעלה תקופה ארוכה יותר.'}';

/// The five questions of the page, in the order they are listed.
enum Question { sources, bestSource, stops, artists, styles }

String questionTitle(Question q) => switch (q) {
  Question.sources => 'מאיפה מגיעות הפניות',
  Question.bestSource => 'איזה מקור נסגר הכי טוב',
  Question.stops => 'איפה לקוחות עוצרים',
  Question.artists => 'מקעקעים',
  Question.styles => 'סגנונות',
};

/// A question's answer on its row: one line, and a figure with a word under it when there is one to show.
class Answer {
  const Answer(this.text, {this.figure, this.caption, this.concluded = true, String? lead}) : lead = lead ?? '$text.';

  final String text;
  final String? figure;
  final String? caption;

  /// False when the line states what is there without naming a winner (too few inquiries, or nothing to compare).
  final bool concluded;

  /// The answer as a whole sentence, for the top of the question's own pane on a computer.
  final String lead;
}

Answer answerFor(Question q, InquiriesReport r) => switch (q) {
  Question.sources => _sources(r),
  Question.bestSource => _bestSource(r),
  Question.stops => _stops(r),
  Question.artists => _artists(r),
  Question.styles => _styles(r),
};

int _sum(Iterable<int> values) => values.fold(0, (a, b) => a + b);

/// The names of the rows that share first place; empty when more than two do, since then nothing leads.
String? _leaders(List<String> names) => switch (names.length) {
  1 => names.first,
  2 => '${names[0]} ו${names[1]}, באותה מידה',
  _ => null,
};

Answer _sources(InquiriesReport r) {
  final known = [for (final s in r.sources) if (s.known) s];
  if (known.isEmpty) {
    final unknown = _sum(r.sources.where((s) => s.source == unknownSource).map((s) => s.inquiries));
    return unknown == 0 && r.inquiries > 0
        ? Answer('מקורות אחרים', figure: '${r.inquiries}', caption: 'פניות', concluded: false)
        : Answer('לא ידוע עדיין', figure: '$unknown', caption: 'בלי מקור', concluded: false);
  }
  if (r.tooFew) {
    return Answer(
      known.take(3).map((s) => sourceName(s.source)).join(', '),
      figure: '${_sum(known.map((s) => s.inquiries))}',
      caption: 'עם מקור ידוע',
      concluded: false,
    );
  }
  final top = known.first;
  final first = [for (final s in known) if (s.inquiries == top.inquiries) s];
  if (first.length > 1) {
    return Answer(
      _leaders([for (final s in first) sourceName(s.source)]) ?? 'אין מקור שבולט מעל האחרים',
      figure: '${top.inquiries}',
      caption: 'פניות לכל אחד',
      concluded: false,
    );
  }
  final from = _fromSource[top.source] ?? 'מ${sourceName(top.source)}';
  return Answer(
    'הכי הרבה $from',
    figure: '${top.inquiries}',
    caption: 'מתוך ${r.inquiries}',
    lead: 'הכי הרבה פניות מגיעות $from: ${top.inquiries} מתוך ${r.inquiries}.',
  );
}

Answer _bestSource(InquiriesReport r) {
  if (r.tooFew) return const Answer(notEnoughToKnow, concluded: false);
  final best = r.bestSource;
  if (best == null) {
    return const Answer(
      'אין עדיין מקור עם מספיק פניות',
      concluded: false,
      lead: 'אין עדיין מקור עם מספיק פניות. מקור נכנס להשוואה כשיש לו ${InquiriesReport.enoughInquiries} פניות לפחות ותור אחד.',
    );
  }
  final name = sourceName(best.source);
  return Answer(
    name,
    figure: '${best.booked} מתוך ${best.inquiries}',
    caption: 'הפכו לתור',
    lead: '$name: ${best.booked} מתוך ${best.inquiries} פניות הפכו לתור.',
  );
}

Answer _stops(InquiriesReport r) {
  if (r.tooFew) return const Answer(notEnoughToKnow, concluded: false);
  final stopped = [for (final s in r.stops) if (s.stopped) s];
  if (stopped.isEmpty) return const Answer('אף לקוח לא עצר בדרך', concluded: false);
  final top = stopped.first;
  final caption = top.count == 1 ? 'לקוח' : 'לקוחות';
  if (stopped.where((s) => s.count == top.count).length > 1) {
    return Answer('בכמה מקומות, באותה מידה', figure: '${top.count}', caption: '$caption בכל מקום', concluded: false);
  }
  final where = _stopWhere[top.stop] ?? 'במקום אחר';
  return Answer(
    where,
    figure: '${top.count}',
    caption: caption,
    lead: 'הכי הרבה לקוחות עוצרים $where: ${top.count} מתוך ${_sum(stopped.map((s) => s.count))} שעצרו.',
  );
}

Answer _artists(InquiriesReport r) {
  if (r.artists.isEmpty) return const Answer('אף פנייה עוד לא הגיעה למקעקע', concluded: false);
  final reached = _sum(r.artists.map((a) => a.inquiries));
  final named = [for (final a in r.artists) if (a.staffId != null) a];
  if (named.isEmpty) {
    return Answer('בלי העדפה למקעקע', figure: '$reached', caption: reached == 1 ? 'פנייה' : 'פניות', concluded: false);
  }
  if (r.tooFew) {
    return Answer(named.take(3).map(_artistInText).join(', '), figure: '$reached', caption: 'הגיעו למקעקע', concluded: false);
  }
  final top = named.first;
  final first = [for (final a in named) if (a.inquiries == top.inquiries) a];
  if (first.length > 1) {
    return Answer(
      _leaders([for (final a in first) _artistInText(a)]) ?? 'הפניות מתחלקות בין המקעקעים',
      figure: '${top.inquiries}',
      caption: 'פניות לכל אחד',
      concluded: false,
    );
  }
  return Answer(
    'הכי הרבה פניות ל${_artistInText(top)}',
    figure: '${top.inquiries}',
    caption: 'מתוך $reached',
    lead: 'הכי הרבה פניות ל${_artistInText(top)}: ${top.inquiries} מתוך $reached שהגיעו למקעקע.',
  );
}

Answer _styles(InquiriesReport r) {
  if (r.styles.isEmpty) return const Answer('אף פנייה עוד לא ביקשה לקבוע', concluded: false);
  final asked = _sum(r.styles.map((s) => s.inquiries));
  final named = [for (final s in r.styles) if (s.named) s];
  if (named.isEmpty) return Answer('הסגנון לא עלה בשיחות', figure: '$asked', caption: 'בלי סגנון', concluded: false);
  if (r.tooFew) {
    return Answer(named.take(3).map((s) => styleName(s.style)).join(', '), figure: '$asked', caption: 'ביקשו לקבוע', concluded: false);
  }
  final top = named.first;
  final first = [for (final s in named) if (s.inquiries == top.inquiries) s];
  if (first.length > 1) {
    return Answer(
      _leaders([for (final s in first) styleName(s.style)]) ?? 'אין סגנון שבולט מעל האחרים',
      figure: '${top.inquiries}',
      caption: 'פניות לכל אחד',
      concluded: false,
    );
  }
  return Answer(
    'הכי מבוקש: ${styleName(top.style)}',
    figure: '${top.inquiries}',
    caption: 'מתוך $asked',
    lead: 'הסגנון המבוקש ביותר הוא ${styleName(top.style)}: ${top.inquiries} מתוך $asked שביקשו לקבוע.',
  );
}

/// The known sources with enough inquiries to compare, the one that closes best first; and the names of those with too
/// few to compare.
({List<SourceCount> compared, List<String> tooFew}) sourcesByClosing(InquiriesReport r) {
  final known = [for (final s in r.sources) if (s.known) s];
  final compared = [for (final s in known) if (s.inquiries >= InquiriesReport.enoughInquiries) s]
    ..sort((a, b) {
      final byRate = (b.booked * a.inquiries).compareTo(a.booked * b.inquiries);
      return byRate != 0 ? byRate : b.inquiries.compareTo(a.inquiries);
    });
  return (
    compared: compared,
    tooFew: [for (final s in known) if (s.inquiries < InquiriesReport.enoughInquiries) sourceName(s.source)],
  );
}
