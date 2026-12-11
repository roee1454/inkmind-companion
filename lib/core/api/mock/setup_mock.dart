/// The calls behind the setup checklist card on the home screen: the server's record of what was skipped, and the
/// settings each item points at (WhatsApp connection, deposit instructions, FAQ, closures).
///
/// The starting state comes from the preset's `setup` block, so one preset can have everything done (the card stays
/// hidden) and another can have nothing done:
///
/// ```json
/// "setup": { "whatsappConfigured": false, "paymentInstructions": null, "faq": 0, "closures": 0,
///            "dismissed": ["faq"], "cardDismissed": false }
/// ```
///
/// Absent keys mean "done": WhatsApp connected, deposit instructions written, three FAQ entries, two closures.
class SetupMock {
  SetupMock(Map<String, dynamic> config)
    : _whatsapp = config['whatsappConfigured'] as bool? ?? true,
      _payment = config.containsKey('paymentInstructions') ? config['paymentInstructions'] as String? : 'ביט או העברה בנקאית: 050-1234567',
      _dismissed = {for (final id in (config['dismissed'] as List?) ?? const []) '$id'},
      _cardDismissed = config['cardDismissed'] as bool? ?? false {
    for (var i = 0; i < ((config['faq'] as num?)?.toInt() ?? 3); i++) {
      _faq.add({'id': 'faq-${i + 1}', 'question': _questions[i % _questions.length], 'answer': _answers[i % _answers.length]});
    }
    for (var i = 0; i < ((config['closures'] as num?)?.toInt() ?? 2); i++) {
      final day = DateTime.now().add(Duration(days: 20 + i * 14));
      _closures.add({'id': 'closure-${i + 1}', 'date': _date(day), 'reason': 'סגור (מדומה)', 'isRecurring': false, 'source': 'manual'});
    }
  }

  static const _items = ['whatsapp', 'deposit_method', 'google_calendar', 'team', 'closures', 'faq'];
  static const _questions = ['כמה כואב קעקוע?', 'איך מתכוננים לתור?', 'מה מדיניות הביטולים?'];
  static const _answers = ['תלוי במיקום. אנחנו מתאימים את הקצב אליכם.', 'לאכול טוב, לשתות מים ולהגיע רגועים.', 'ביטול עד 24 שעות לפני התור ללא חיוב.'];

  final bool _whatsapp;
  String? _payment;
  final Set<String> _dismissed;
  bool _cardDismissed;
  final List<Map<String, dynamic>> _faq = [];
  final List<Map<String, dynamic>> _closures = [];
  Map<String, dynamic> _policyExtra = {};
  var _seq = 0;

  static String _date(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> _checklist() => {
    'items': {for (final id in _items) id: {'dismissed': _dismissed.contains(id)}},
    'cardDismissed': _cardDismissed,
  };

  /// Answers `setup.*` handlers. Returns the response body (null for an empty answer).
  Object? handle(String name, Map<String, dynamic> body, Map<String, String> params) {
    switch (name) {
      case 'setup.checklist':
        return _checklist();
      case 'setup.dismissItem':
        _dismissed.add(params['itemId'] ?? '');
        return _checklist();
      case 'setup.dismissCard':
        _cardDismissed = true;
        return _checklist();
      case 'setup.whatsappStatus':
        return {'configured': _whatsapp};
      case 'setup.policyGet':
        return _policy();
      case 'setup.policyUpdate':
        if (body.containsKey('paymentInstructions')) {
          final text = body['paymentInstructions'];
          _payment = text is String && text.trim().isNotEmpty ? text : null;
        }
        _policyExtra = {..._policyExtra, for (final e in body.entries) if (e.key != 'paymentInstructions') e.key: e.value};
        return _policy();
      case 'setup.faqList':
        return List<Map<String, dynamic>>.of(_faq);
      case 'setup.faqCreate':
        final entry = {'id': 'faq-new-${++_seq}', 'question': body['question'] ?? '', 'answer': body['answer'] ?? ''};
        _faq.add(entry);
        return entry;
      case 'setup.closuresList':
        return List<Map<String, dynamic>>.of(_closures);
      case 'setup.closuresCreate':
        final entry = {
          'id': 'closure-new-${++_seq}',
          'date': body['date'] ?? _date(DateTime.now()),
          'reason': body['reason'],
          'isRecurring': body['isRecurring'] ?? false,
          'source': 'manual',
        };
        _closures.add(entry);
        return entry;
    }
    throw StateError('Unknown setup mock handler: $name');
  }

  Map<String, dynamic> _policy() => {
    'paymentInstructions': _payment,
    'reviewLink': null,
    'cancellationCutoffHours': 24,
    'healthDeclarationFormUrl': null,
    'healthDeclarationValidityMonths': 12,
    'depositRequired': true,
    'depositAmount': 300,
    ..._policyExtra,
  };
}
