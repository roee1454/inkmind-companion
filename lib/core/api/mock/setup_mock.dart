/// The calls behind the studio setup (`GET /onboarding/setup`) and the settings pages its steps point at (WhatsApp
/// connection, payment and deposit, FAQ, closures, project policy, the assistant). Steps that depend on the team or the
/// calendar (work hours, Google Calendar, portfolio, team) are read from the adapter's staff, which passes them to [view].
///
/// The starting state comes from the preset's `setup` block, so one preset can have everything done (the card stays
/// hidden) and another can have nothing done:
///
/// ```json
/// "setup": { "whatsappConfigured": false, "paymentInstructions": null, "faq": 0, "closures": 0,
///            "notifications": false, "dismissed": ["faq"], "cardDismissed": false }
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
/// | `healthForm` / `reviewLink` | none | A health-form link / Google review link already written. |
/// | `notifications` | `true` | `false`: the signed-in person has no device registered for notifications. |
/// | `dismissed` / `cardDismissed` | none / `false` | Skipped steps (stage 2 and 3 only) and whether the studio hid the setup card. |
class SetupMock {
  SetupMock(Map<String, dynamic> config)
    : _whatsapp = config['whatsappConfigured'] as bool? ?? true,
      _waTestFails = config['whatsappTest'] == 'fail',
      _waErrors = (config['whatsappErrors'] as num?)?.toInt() ?? 0,
      googleConfigured = config['googleConfigured'] as bool? ?? true,
      _notifications = config['notifications'] as bool? ?? true,
      _dismissed = {for (final id in (config['dismissed'] as List?) ?? const []) '$id'},
      _cardDismissed = config['cardDismissed'] as bool? ?? false {
    _policyState = {
      'paymentInstructions': config.containsKey('paymentInstructions') ? config['paymentInstructions'] as String? : 'ביט או העברה בנקאית: 050-1234567',
      'reviewLink': config['reviewLink'] as String?,
      'cancellationCutoffHours': 24,
      'healthDeclarationFormUrl': config['healthForm'] as String?,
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
    for (var i = 0; i < ((config['faq'] as num?)?.toInt() ?? 3); i++) {
      final at = i % _questions.length;
      _faq.add({'id': 'faq-${i + 1}', 'question': _questions[at], 'answer': _answers[at], 'location': at == 0 ? _pin : null});
    }
    final now = DateTime.now();
    for (var i = 0; i < ((config['closures'] as num?)?.toInt() ?? 4); i++) {
      // The first four are the interesting kinds (one-off, yearly, from the holiday list, already past); any more are plain days further out.
      final seeded = i < _closureSeeds.length;
      final (reason, month, day, offset, recurring, hebcal) = seeded ? _closureSeeds[i] : ('סגור (מדומה)', 0, 0, 60 + i * 14, false, false);
      if (hebcal) {
        // The studio is closed for this holiday every year: one closure for each of its days.
        _closeHoliday(_holidayTable.firstWhere((h) => h.hebrew == reason).key);
        continue;
      }
      _closures.add({
        'id': 'closure-${i + 1}',
        'date': _date(month == 0 ? now.add(Duration(days: offset)) : _nextDay(now, month, day)),
        'reason': reason,
        'isRecurring': recurring,
        'source': 'manual',
        'holidayKey': null,
      });
    }
  }

  /// The next [month]/[day] on or after [from].
  static DateTime _nextDay(DateTime from, int month, int day) {
    final today = DateTime(from.year, from.month, from.day);
    final thisYear = DateTime(from.year, month, day);
    return thisYear.isBefore(today) ? DateTime(from.year + 1, month, day) : thisYear;
  }

  /// The steps in the server's order, with their stage.
  static const _steps = <(String, int)>[
    ('whatsapp', 1),
    ('work_hours', 1),
    ('google_calendar', 1),
    ('payment', 1),
    ('faq', 2),
    ('health_form', 2),
    ('policies', 2),
    ('closures', 2),
    ('portfolio', 2),
    ('past_chats', 3),
    ('team', 3),
    ('notifications', 3),
    ('review_link', 3),
  ];
  static const _questions = [
    'מה הכתובת של הסטודיו?',
    'כמה כואב קעקוע?',
    'איך מתכוננים לתור?',
    'מה מדיניות הביטולים?',
    'אפשר להגיע עם חבר?',
    'כמה זמן לוקחת ההחלמה?',
    'מה עושים אם הקעקוע מגרד?',
  ];
  /// The place whose pin goes out with the address.
  static const _pin = {'latitude': 32.006199, 'longitude': 34.951401, 'name': 'Ink Mind Tattoo & Piercing', 'address': 'הדקל 30, שוהם'};
  static const _answers = [
    '📍 הדקל 30, שוהם.',
    'תלוי במיקום. אנחנו מתאימים את הקצב אליכם.',
    'לאכול טוב, לשתות מים ולהגיע רגועים.',
    'ביטול עד 24 שעות לפני התור ללא חיוב.',
    'כן, מלווה אחד מוזמן להישאר איתכם בסטודיו.',
    'בדרך כלל שבועיים עד שלושה. נשלח הוראות טיפול אחרי התור.',
    'גרד קל זה נורמלי. אל תגרדו, אפשר למרוח משחה ולפנות אלינו אם זה לא עובר.',
  ];

  /// reason, then either a fixed month and day (the next one) or, with month 0, days from today; recurring; a holiday the studio is
  /// closed for every year (the reason is its Hebrew name).
  static const _closureSeeds = <(String, int, int, int, bool, bool)>[
    ('חופשה משפחתית', 0, 0, 21, false, false),
    ('ראש השנה האזרחית', 1, 1, 0, true, false),
    ('פסח', 4, 22, 0, false, true),
    ('אירוע משפחתי', 0, 0, -30, false, false),
  ];

  /// Jewish holidays as (key, title, Hebrew name, month, day, days in a row, minor). Fixed month and day every year: a mock, not a calendar.
  static const _holidayTable = <({String key, String title, String hebrew, int month, int day, int days, bool minor})>[
    (key: 'tu-bishvat', title: 'Tu BiShvat', hebrew: 'ט״ו בשבט', month: 1, day: 23, days: 1, minor: true),
    (key: 'purim', title: 'Purim', hebrew: 'פורים', month: 3, day: 23, days: 1, minor: false),
    (key: 'pesach', title: 'Pesach', hebrew: 'פסח', month: 4, day: 22, days: 8, minor: false),
    (key: 'lag-baomer', title: 'Lag BaOmer', hebrew: 'ל״ג בעומר', month: 5, day: 25, days: 1, minor: true),
    (key: 'shavuot', title: 'Shavuot', hebrew: 'שבועות', month: 6, day: 11, days: 2, minor: false),
    (key: 'rosh-hashana', title: 'Rosh Hashana', hebrew: 'ראש השנה', month: 9, day: 12, days: 2, minor: false),
    (key: 'yom-kippur', title: 'Yom Kippur', hebrew: 'יום כיפור', month: 9, day: 21, days: 1, minor: false),
    (key: 'sukkot', title: 'Sukkot', hebrew: 'סוכות', month: 9, day: 26, days: 7, minor: false),
    (key: 'simchat-torah', title: 'Simchat Torah', hebrew: 'שמחת תורה', month: 10, day: 4, days: 1, minor: false),
    (key: 'chanukah', title: 'Chanukah', hebrew: 'חנוכה', month: 12, day: 5, days: 8, minor: false),
  ];

  final bool _whatsapp;

  /// The server holds WhatsApp credentials (the line is connected).
  bool get whatsappConfigured => _whatsapp;
  final bool _waTestFails;
  final int _waErrors;

  /// Whether the server holds Google credentials; the adapter answers 503 to "connect a calendar" when it does not.
  final bool googleConfigured;
  final bool _notifications;
  final Set<String> _dismissed;
  bool _cardDismissed;
  late Map<String, dynamic> _policyState;
  late Map<String, dynamic> _project;
  final List<Map<String, dynamic>> _faq = [];
  final List<Map<String, dynamic>> _closures = [];
  var _seq = 0;

  static String _date(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static bool _filled(Object? v) => v is String && v.trim().isNotEmpty;

  /// The setup as the server computes it. [studio] holds the steps the adapter knows from its staff: `work_hours`,
  /// `google_calendar`, `portfolio`, `team`, and `past_chats` from the history it keeps.
  Map<String, dynamic> view(Map<String, bool> studio) {
    final done = <String, bool>{
      ...studio,
      'whatsapp': _whatsapp,
      'payment': _filled(_policyState['paymentInstructions']),
      'faq': _faq.isNotEmpty,
      'health_form': _filled(_policyState['healthDeclarationFormUrl']),
      'policies': _project['touchUpPolicy'] != null,
      'closures': _closures.isNotEmpty,
      'notifications': _notifications,
      'review_link': _filled(_policyState['reviewLink']),
    };
    final steps = [
      for (final (id, stage) in _steps)
        {'id': id, 'stage': stage, 'done': done[id] ?? false, 'dismissed': stage > 1 && _dismissed.contains(id)},
    ];
    bool open(Map<String, dynamic> s) => s['done'] != true && s['dismissed'] != true;
    final stage = steps.where(open).map((s) => s['stage'] as int).fold<int?>(null, (a, b) => a == null || b < a ? b : a);
    return {
      'steps': steps,
      'stage': stage,
      'botReady': steps.where((s) => s['stage'] == 1).every((s) => s['done'] == true),
      'cardDismissed': _cardDismissed,
    };
  }

  /// Answers `setup.*` handlers. Returns the response body (null for an empty answer). [template] is the route's file, if it has one.
  /// [studio] is what [view] needs from the adapter's staff (only read by the `setup.get/skip/hide` handlers).
  Object? handle(String name, Map<String, dynamic> body, Map<String, String> params, [Object? template, Map<String, bool> studio = const {}]) {
    switch (name) {
      case 'setup.skip':
        final id = params['stepId'] ?? '';
        if (_steps.any((s) => s.$1 == id && s.$2 == 1)) throw SetupMockProblem('setup_step_required');
        _dismissed.add(id);
        return view(studio);
      case 'setup.hide':
        if (view(studio)['botReady'] != true) throw SetupMockProblem('setup_not_ready');
        _cardDismissed = true;
        return view(studio);
      case 'setup.get':
        return view(studio);

      // ── WhatsApp ──
      case 'setup.whatsappStatus':
        return {'configured': _whatsapp};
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
        final includeMinor = params['q.includeMinor'] == 'true';
        final out = <Map<String, dynamic>>[];
        for (final h in _holidayTable) {
          final closed = _closures.any((c) => c['holidayKey'] == h.key);
          if (h.minor && !includeMinor && !closed) continue;
          out.add({
            'key': h.key,
            'title': h.title,
            'hebrew': h.hebrew,
            'date': _date(_nextDay(today, h.month, h.day)),
            'days': h.days,
            'minor': h.minor,
            'closed': closed,
          });
        }
        out.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
        return out;
      case 'setup.holidayClose':
        final key = params['key'] ?? '';
        if (!_holidayTable.any((h) => h.key == key)) throw SetupMockProblem('not_found');
        _closeHoliday(key);
        return _holidayEntry(key);
      case 'setup.holidayOpen':
        final key = params['key'] ?? '';
        if (!_closures.any((c) => c['holidayKey'] == key)) throw SetupMockProblem('not_found');
        _closures.removeWhere((c) => c['holidayKey'] == key);
        return null;
    }
    throw StateError('Unknown setup mock handler: $name');
  }

  /// One closure for each day of the holiday in the next three years (the server does ten), none twice.
  void _closeHoliday(String key) {
    final h = _holidayTable.firstWhere((h) => h.key == key);
    final today = DateTime.now();
    final from = DateTime(today.year, today.month, today.day);
    final taken = {
      for (final c in _closures)
        if (c['holidayKey'] == key) c['date'],
    };
    for (var year = today.year; year <= today.year + 2; year++) {
      for (var i = 0; i < h.days; i++) {
        final date = DateTime(year, h.month, h.day + i);
        if (date.isBefore(from) || !taken.add(_date(date))) continue;
        _closures.add({
          'id': 'closure-${key}-${_date(date)}',
          'date': _date(date),
          'reason': h.hebrew,
          'isRecurring': false,
          'source': 'hebcal',
          'holidayKey': key,
        });
      }
    }
  }

  Map<String, dynamic> _holidayEntry(String key) {
    final h = _holidayTable.firstWhere((h) => h.key == key);
    return {
      'key': h.key,
      'title': h.title,
      'hebrew': h.hebrew,
      'date': _date(_nextDay(DateTime.now(), h.month, h.day)),
      'days': h.days,
      'minor': h.minor,
      'closed': true,
    };
  }

  Map<String, dynamic> _addClosure(Map<String, dynamic> body) {
    final reason = (body['reason'] as String?)?.trim();
    final entry = {
      'id': 'closure-new-${++_seq}',
      'date': body['date'] ?? _date(DateTime.now()),
      'reason': reason == null || reason.isEmpty ? null : reason,
      'isRecurring': body['isRecurring'] ?? false,
      'source': body['source'] ?? 'manual',
      'holidayKey': null,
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
