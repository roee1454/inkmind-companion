import '../../bot_cards/logic/bot_card_format.dart';
import '../data/parked_question_models.dart';

/// Where the booking is, in a few words, for the line of context beside a question.
String requestStageLabel(String state) => switch (state) {
  'choosing_kind' => 'בחירת סוג',
  'choosing_artist' => 'בחירת מקעקע',
  'collecting_details' => 'איסוף פרטים',
  'awaiting_estimate' => 'מחכה להערכה',
  'choosing_slot' => 'בחירת מועד',
  'confirming_slot' => 'אישור מועד',
  'awaiting_staff' => 'מחכה לצוות',
  'approved' => 'נקבע תור',
  _ => 'הבקשה נסגרה',
};

/// "בקשה: קעקוע אצל רואי, בחירת מועד", "הבקשה נסגרה", or null when the customer asked outside a booking.
String? requestLine(ParkedRequest? r) {
  if (r == null) return null;
  if (r.closed) return 'הבקשה נסגרה';
  final what = [if (r.kind != null) botAppointmentKindLabel(r.kind), if (r.artistName != null) 'אצל ${r.artistName}'].join(' ');
  return 'בקשה: ${[if (what.isNotEmpty) what, requestStageLabel(r.state)].join(', ')}';
}

/// What the answer field starts with, so the customer knows which question it answers after the booking moved on.
String answerPrefix(ParkedTopic t) => 'לגבי ${t.label}: ';

/// The line under a question: what was asked, how long ago, how often, and that the bot carries on.
String questionSubtitle(ParkedQuestion q, DateTime now) => [
  q.question,
  botCardSince(q.createdAt, now),
  if (q.askCount > 1) 'שאל/ה ${q.askCount} פעמים' else 'הבוט ממשיך בהזמנה',
].join(' · ');

/// The same line where the question itself is the title. [botGoesOn]: the bot is still on duty in the conversation.
String questionMeta(ParkedQuestion q, DateTime now, {required bool botGoesOn}) => [
  'שאלה מחכה לתשובה',
  botCardSince(q.createdAt, now),
  if (q.askCount > 1) 'שאל/ה ${q.askCount} פעמים' else if (botGoesOn) 'הבוט ממשיך בהזמנה',
].join(' · ');

/// The FAQ answers worth offering for a question: those that share a word with it (the topic's or the question's), the
/// rest after them. Words shorter than three letters (and the Hebrew prefixes ה, ו, ב, ל, מ, ש) do not count.
List<T> rankFaq<T>(List<T> faq, ParkedQuestion q, {required String Function(T) text}) {
  Set<String> words(String s) => {
    for (final w in s.split(RegExp(r'[\s,.?!:;׳"״()\-]+')))
      if (w.length >= 3) w.replaceFirst(RegExp('^[הובלמש]'), ''),
  };
  final mine = words('${q.question} ${q.topic.label} ${q.customerWords ?? ''}');
  int score(T e) => words(text(e)).intersection(mine).length;
  final scored = [for (final e in faq) (e, score(e))]..sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final s in scored) s.$1];
}
