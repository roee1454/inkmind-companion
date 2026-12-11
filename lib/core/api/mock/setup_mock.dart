/// The calls behind the setup checklist card and the settings pages: the server's record of what was skipped, and the
/// settings each item points at (WhatsApp connection, payment and deposit, FAQ, closures, project policy, the assistant).
///
/// The starting state comes from the preset's `setup` block, so one preset can have everything done (the card stays
/// hidden) and another can have nothing done:
///
/// ```json
/// "setup": { "whatsappConfigured": false, "paymentInstructions": null, "faq": 0, "closures": 0,
///            "dismissed": ["faq"], "cardDismissed": false }
/// ```
///
/// Absent keys mean "done": WhatsApp connected, deposit instructions written, three FAQ entries, four closures.
///
/// | Key | Default | What it sets |
/// | --- | --- | --- |
/// | `whatsappConfigured` | `true` | The server holds WhatsApp credentials (the line is connected). |
/// | `whatsappTest` | `"ok"` | `"fail"`: the live connection test is refused by Meta. |
/// | `whatsappErrors` | `0` | How many entries the WhatsApp error log holds. |
/// | `googleConfigured` | `true` | `false`: the server has no Google credentials, so connecting a calendar answers 503. |
/// | `paymentInstructions` | a Bit number | `null`: nothing written yet. |
/// | `depositRequired` / `depositAmount` | `true` / `300` | The deposit rule. |
/// | `faq` / `closures` | `3` / `4` | How many entries exist. |
/// | `projectPolicy` | touch-ups free for 30 days, the rest open | Fields over the project-policy defaults (`null` = open). |
/// | `ai` | on, 0.7, house rules | Fields over the assistant's defaults. |
/// | `dismissed` / `cardDismissed` | none / `false` | The checklist's own bookkeeping. |
class SetupMock {
  SetupMock(Map<String, dynamic> config)
    : _whatsapp = config['whatsappConfigured'] as bool? ?? true,
      _waTestFails = config['whatsappTest'] == 'fail',
      _waErrors = (config['whatsappErrors'] as num?)?.toInt() ?? 0,
      googleConfigured = config['googleConfigured'] as bool? ?? true,
      _dismissed = {for (final id in (config['dismissed'] as List?) ?? const []) '$id'},
      _cardDismissed = config['cardDismissed'] as bool? ?? false {
    _policyState = {
      'paymentInstructions': config.containsKey('paymentInstructions') ? config['paymentInstructions'] as String? : 'ביט או העברה בנקאית: 050-1234567',
      'reviewLink': null,
      'cancellationCutoffHours': 24,
      'healthDeclarationFormUrl': null,
      'healthDeclarationValidityMonths': 12,
      'depositRequired': config['depositRequired'] as bool? ?? true,
      'depositAmount': config.containsKey('depositAmount') ? (config['depositAmount'] as num?)?.toInt() : 300,
    };
    _project = {
      'touchUpPolicy': 'free_within_days',
      'touchUpFreeDays': 30,
      'depositApplication': null,
      'depositPerSession': null,
      'healingPeriodDays': 21,
      'consultationFollowupDays': null,
      'consultationLostAfterDays': null,
      'inquiryLostAfterDays': null,
      'dormantAfterMonths': null,
      'postProjectFeedback': null,
      'easyReviewLink': null,
      ...((config['projectPolicy'] as Map?)?.cast<String, dynamic>() ?? const {}),
    };
    _ai = {
      'aiEnabled': true,
      'temperature': 0.7,
      'maxTokens': null,
      'systemInstructions': 'תמיד לדבר בלשון רבים ובחום. לא להבטיח מחירים לפני ייעוץ.',
      ...((config['ai'] as Map?)?.cast<String, dynamic>() ?? const {}),
    };
    for (var i = 0; i < ((config['faq'] as num?)?.toInt() ?? 3); i++) {
      _faq.add({'id': 'faq-${i + 1}', 'question': _questions[i % _questions.length], 'answer': _answers[i % _answers.length]});
    }
    final now = DateTime.now();
    for (var i = 0; i < ((config['closures'] as num?)?.toInt() ?? 4); i++) {
      // The first four are the interesting kinds (one-off, yearly, from the holiday list, already past); any more are plain days further out.
      final seeded = i < _closureSeeds.length;
      final (reason, month, day, offset, recurring, hebcal) = seeded ? _closureSeeds[i] : ('סגור (מדומה)', 0, 0, 60 + i * 14, false, false);
      _closures.add({
        'id': 'closure-${i + 1}',
        'date': _date(month == 0 ? now.add(Duration(days: offset)) : _nextDay(now, month, day)),
        'reason': reason,
        'isRecurring': recurring,
        'source': hebcal ? 'hebcal' : 'manual',
      });
    }
  }

  /// The next [month]/[day] on or after [from].
  static DateTime _nextDay(DateTime from, int month, int day) {
    final today = DateTime(from.year, from.month, from.day);
    final thisYear = DateTime(from.year, month, day);
    return thisYear.isBefore(today) ? DateTime(from.year + 1, month, day) : thisYear;
  }

  static const _items = ['whatsapp', 'deposit_method', 'google_calendar', 'team', 'closures', 'faq'];
  static const _questions = [
    'כמה כואב קעקוע?',
    'איך מתכוננים לתור?',
    'מה מדיניות הביטולים?',
    'אפשר להגיע עם חבר?',
    'כמה זמן לוקחת ההחלמה?',
    'מה עושים אם הקעקוע מגרד?',
  ];
  static const _answers = [
    'תלוי במיקום. אנחנו מתאימים את הקצב אליכם.',
    'לאכול טוב, לשתות מים ולהגיע רגועים.',
    'ביטול עד 24 שעות לפני התור ללא חיוב.',
    'כן, מלווה אחד מוזמן להישאר איתכם בסטודיו.',
    'בדרך כלל שבועיים עד שלושה. נשלח הוראות טיפול אחרי התור.',
    'גרד קל זה נורמלי. אל תגרדו, אפשר למרוח משחה ולפנות אלינו אם זה לא עובר.',
  ];

  /// reason, then either a fixed month and day (the next one) or, with month 0, days from today; recurring; from the holiday list.
  static const _closureSeeds = <(String, int, int, int, bool, bool)>[
    ('חופשה משפחתית', 0, 0, 21, false, false),
    ('ראש השנה האזרחית', 1, 1, 0, true, false),
    ('פסח', 4, 22, 0, false, true),
    ('אירוע משפחתי', 0, 0, -30, false, false),
  ];

  /// Jewish holidays as (title, Hebrew name, month, day). Fixed month and day every year: a mock, not a calendar.
  static const _holidayTable = <(String, String, int, int)>[
    ('Rosh Hashana', 'ראש השנה', 9, 12),
    ('Yom Kippur', 'יום כיפור', 9, 21),
    ('Sukkot', 'סוכות', 9, 26),
    ('Simchat Torah', 'שמחת תורה', 10, 4),
    ('Chanukah: 1 Candle', 'חנוכה', 12, 5),
    ('Purim', 'פורים', 3, 23),
    ('Pesach', 'פסח', 4, 22),
    ('Shavuot', 'שבועות', 6, 11),
  ];

  final bool _whatsapp;
  final bool _waTestFails;
  final int _waErrors;

  /// Whether the server holds Google credentials; the adapter answers 503 to "connect a calendar" when it does not.
  final bool googleConfigured;
  final Set<String> _dismissed;
  bool _cardDismissed;
  late Map<String, dynamic> _policyState;
  late Map<String, dynamic> _project;
  late Map<String, dynamic> _ai;
  final List<Map<String, dynamic>> _faq = [];
  final List<Map<String, dynamic>> _closures = [];
  var _seq = 0;

  static String _date(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> _checklist() => {
    'items': {
      for (final id in _items) id: {'dismissed': _dismissed.contains(id)},
    },
    'cardDismissed': _cardDismissed,
  };

  /// Answers `setup.*` handlers. Returns the response body (null for an empty answer). [template] is the route's file, if it has one.
  Object? handle(String name, Map<String, dynamic> body, Map<String, String> params, [Object? template]) {
    switch (name) {
      case 'setup.checklist':
        return _checklist();
      case 'setup.dismissItem':
        _dismissed.add(params['itemId'] ?? '');
        return _checklist();
      case 'setup.dismissCard':
        _cardDismissed = true;
        return _checklist();

      // ── WhatsApp ──
      case 'setup.whatsappStatus':
        return {'configured': _whatsapp};
      case 'setup.templates':
        return _whatsapp ? template : {'templates': [], 'hasApprovedTemplates': false};
      case 'setup.waSettings':
        return {
          'phoneNumberId': _whatsapp ? '1012345678901234' : '',
          'businessAccountId': _whatsapp ? '1098765432109876' : '',
          'verifyToken': '',
          'hasAccessToken': _whatsapp,
          'hasAppSecret': _whatsapp,
          'hasPhoneNumberId': _whatsapp,
          'hasBusinessAccountId': _whatsapp,
          'hasVerifyToken': _whatsapp,
        };
      case 'setup.waTest':
        if (!_whatsapp) throw SetupMockProblem('whatsapp_not_configured');
        if (_waTestFails) throw SetupMockProblem('whatsapp_connection_failed');
        return {'displayPhoneNumber': '+972 50-123-4567', 'verifiedName': 'INK MIND Tattoo'};
      case 'setup.waErrors':
        const sources = ['webhook_processing', 'test_connection', 'webhook_signature', 'conversation_turn_queue'];
        const messages = [
          'בדיקת החיבור נכשלה (401): Invalid OAuth access token.',
          'חתימת ה-webhook לא תואמת את סוד האפליקציה.',
          'עיבוד הודעה נכנסת נכשל: הלקוח חסום.',
          'תור השיחות: תם הזמן המוקצב לתשובה.',
        ];
        final now = DateTime.now().toUtc();
        return [
          for (var i = 0; i < _waErrors; i++)
            {
              'id': 'wa-error-${i + 1}',
              'source': sources[i % sources.length],
              'message': messages[i % messages.length],
              'createdAt': now.subtract(Duration(minutes: 7 + i * 41)).toIso8601String(),
            },
        ];

      // ── policy ──
      case 'setup.policyGet':
        return _policy();
      case 'setup.policyUpdate':
        final next = {..._policyState};
        for (final e in body.entries) {
          if (!next.containsKey(e.key)) continue;
          final v = e.value;
          // Text left empty means "nothing": the server stores null.
          final text = v is String && const {'paymentInstructions', 'reviewLink', 'healthDeclarationFormUrl'}.contains(e.key);
          next[e.key] = text ? (v.trim().isEmpty ? null : v.trim()) : v;
        }
        if (next['depositRequired'] == true && ((next['depositAmount'] as num?) ?? 0) <= 0) throw SetupMockProblem('deposit_amount_required');
        _policyState = next;
        return _policy();
      case 'setup.projectPolicyGet':
        return {..._project};
      case 'setup.projectPolicyUpdate':
        final next = {
          ..._project,
          for (final e in body.entries)
            if (_project.containsKey(e.key)) e.key: e.value,
        };
        if (next['touchUpPolicy'] == 'free_within_days' && next['touchUpFreeDays'] == null) throw SetupMockProblem('touch_up_days_required');
        _project = next;
        return {..._project};
      case 'setup.aiGet':
        return {..._ai};
      case 'setup.aiUpdate':
        _ai = {
          ..._ai,
          for (final e in body.entries)
            if (_ai.containsKey(e.key)) e.key: e.value,
        };
        return {..._ai};

      // ── FAQ ──
      case 'setup.faqList':
        return List<Map<String, dynamic>>.of(_faq);
      case 'setup.faqCreate':
        final entry = {'id': 'faq-new-${++_seq}', 'question': body['question'] ?? '', 'answer': body['answer'] ?? ''};
        _faq.add(entry);
        return entry;
      case 'setup.faqUpdate':
        final entry = _faq.where((f) => f['id'] == params['id']).firstOrNull ?? (throw SetupMockProblem('not_found'));
        entry
          ..['question'] = body['question'] ?? entry['question']
          ..['answer'] = body['answer'] ?? entry['answer'];
        return entry;
      case 'setup.faqRemove':
        if (!_faq.any((f) => f['id'] == params['id'])) throw SetupMockProblem('not_found');
        _faq.removeWhere((f) => f['id'] == params['id']);
        return null;

      // ── closures ──
      case 'setup.closuresList':
        return List<Map<String, dynamic>>.of(_closures);
      case 'setup.closuresCreate':
        return _addClosure(body);
      case 'setup.closuresBatch':
        final taken = {for (final c in _closures) c['date']};
        final created = <Map<String, dynamic>>[];
        for (final item in ((body['items'] as List?) ?? const []).cast<Map<String, dynamic>>()) {
          if (taken.add(item['date'])) created.add(_addClosure(item));
        }
        return created;
      case 'setup.closuresUpdate':
        final closure = _closures.where((c) => c['id'] == params['id']).firstOrNull ?? (throw SetupMockProblem('not_found'));
        if (body['date'] is String) closure['date'] = body['date'];
        if (body.containsKey('reason')) {
          final reason = (body['reason'] as String?)?.trim();
          closure['reason'] = reason == null || reason.isEmpty ? null : reason;
        }
        return closure;
      case 'setup.closuresGroup':
        final ids = ((body['ids'] as List?) ?? const []).cast<String>();
        final changed = [
          for (final c in _closures)
            if (ids.contains(c['id'])) c,
        ];
        for (final c in changed) {
          c['reason'] = body['reason'];
        }
        return changed;
      case 'setup.closuresRemove':
        if (!_closures.any((c) => c['id'] == params['id'])) throw SetupMockProblem('not_found');
        _closures.removeWhere((c) => c['id'] == params['id']);
        return null;
      case 'setup.holidays':
        final today = DateTime.now();
        final out = <Map<String, dynamic>>[];
        for (var year = today.year; year <= today.year + 2; year++) {
          for (final (title, hebrew, month, day) in _holidayTable) {
            final date = DateTime(year, month, day);
            if (date.isBefore(today)) continue;
            out.add({'title': '$title $year', 'date': _date(date), 'hebrew': hebrew});
          }
        }
        out.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
        return out;
    }
    throw StateError('Unknown setup mock handler: $name');
  }

  Map<String, dynamic> _addClosure(Map<String, dynamic> body) {
    final reason = (body['reason'] as String?)?.trim();
    final entry = {
      'id': 'closure-new-${++_seq}',
      'date': body['date'] ?? _date(DateTime.now()),
      'reason': reason == null || reason.isEmpty ? null : reason,
      'isRecurring': body['isRecurring'] ?? false,
      'source': body['source'] ?? 'manual',
    };
    _closures.add(entry);
    return entry;
  }

  Map<String, dynamic> _policy() => {..._policyState};
}

/// An error answer: [file] names `assets/mock/errors/<file>.json`.
class SetupMockProblem implements Exception {
  SetupMockProblem(this.file);
  final String file;
}
