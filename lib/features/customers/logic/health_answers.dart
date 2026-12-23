import '../data/health_answer.dart';

/// What the form's answers hold beside questions: when it was sent, its address, the order of the questions.
const _notQuestions = {'timestamp', 'form_response_id', 'form_url', 'formresponseid', 'formurl', '_order', 'rawanswers', 'termsaccepted', 'ageconfirmed'};

const _no = {'', 'לא', 'אין', 'אין מן האמור לעיל', 'none', 'no', 'false', 'n/a', '-', 'אין משהו מיוחד', 'אין אלרגיות', 'ללא'};

/// Questions where anything but "no" is for the artist to read before a session.
const _medical = ['תרופות', 'תדרויות', 'מדללי דם', 'סמים', 'אלכוהול', 'הריון', 'הנקה', 'בעיות', 'אלרג'];

/// The questions and answers of a customer's health declaration, in the form's order. [answers] is the customer's
/// `healthDeclarationAnswers`: the question as the form asks it, and what was answered. The same rules pick and mark them
/// on the server for the card that asks staff to approve a form (`health-answers.rules.ts`).
List<HealthAnswer> healthAnswersOf(Map<String, Object?>? answers) {
  if (answers == null) return const [];
  final out = [
    for (final e in answers.entries)
      if (!_notQuestions.contains(e.key.trim().toLowerCase()) && _text(e.value).isNotEmpty)
        HealthAnswer(question: e.key, answer: _text(e.value), alert: !_isNo(e.value) && _medical.any(e.key.contains)),
  ];
  final order = answers['_order'];
  if (order is! List) return out;
  int place(HealthAnswer a) {
    final i = order.indexOf(a.question);
    return i < 0 ? order.length : i;
  }

  // Dart's sort may swap equals: questions the order does not name keep the place they came in.
  final came = {for (final (i, a) in out.indexed) a: i};
  return out..sort((a, b) => place(a) != place(b) ? place(a) - place(b) : came[a]! - came[b]!);
}

String _text(Object? v) => switch (v) {
  null => '',
  true => 'כן',
  false => 'לא',
  final List<Object?> l => [for (final x in l) '$x'.trim()].where((x) => x.isNotEmpty).join(', '),
  _ => '$v'.trim(),
};

bool _isNo(Object? v) => switch (v) {
  null || false => true,
  final List<Object?> l => l.every(_isNo),
  _ => _no.contains('$v'.trim().toLowerCase()),
};
