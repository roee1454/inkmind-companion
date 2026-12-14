import 'dart:math';

/// A generated, deterministic studio for the mock presets: a team, customers with projects and payments, and
/// conversations with messages. The same spec always gives the same data (a fixed seed), so a test can count on it.
///
/// The output has exactly the shapes of the seed files in `assets/mock/`, which are the server's DTOs:
/// `staff/team.json`, `google_calendar/connected.json`, `customers/list.json`, `customers/overviews.json`,
/// `conversations/list.json`, `conversations/messages/<id>.json` and `conversations/appointments/<id>.json`.
/// Times are written as `@now-3d` / `@now+2h`; the adapter turns them into real times when it serves them.
///
/// The spec (all keys optional):
///
/// - `seed` (1): changes every random choice.
/// - `team` (0): members besides the owner. The first is an admin, the rest are artists.
/// - `inactiveMembers` / `pendingInvites` (0): how many of the last members are deactivated / not accepted yet.
/// - `calendarConnected` (`"owner"`): `"none"`, `"owner"`, `"all"`.
/// - `customers` (0): how many customers.
/// - `projects` (`[0, 3]`): fewest and most projects per customer.
/// - `unpaid` (0.2): share of running projects that owe money, with a receipt waiting to be verified.
/// - `chats` (0): how many customers (from the first) have a conversation.
/// - `attention` (0.15): share of conversations where the bot called the staff for help.
/// - `depositsPending` (0.1): share of conversations waiting for the deposit to be paid.
/// - `notifications` (4 when there are conversations, else 0): system notifications. Every conversation with unread messages
///   also has one unread WhatsApp notification, and a few older read ones are added; `0` gives an empty list.
/// - `edge` (false): add customers with awkward data (no name, very long text, English, emoji, mixed directions).
class MockDataset {
  MockDataset(this.spec);

  final Map<String, dynamic> spec;

  static const ownerId = 'mock-staff-owner';
  static const ownerName = 'רואי חיילי';

  static const _first = [
    'דנה', 'יוסי', 'נועה', 'רון', 'מיכל', 'עמית', 'תמר', 'אורן', 'שירה', 'גל',
    'ליאור', 'ענבר', 'הדר', 'אלון', 'מאיה', 'איתי', 'רוני', 'נטע', 'אביב', 'יעל',
    'עידו', 'טל', 'שקד', 'אופיר', 'רותם', 'קורל', 'ניר', 'סתיו', 'אוריה', 'להב',
  ];
  static const _last = [
    'לוי', 'כהן', 'מזרחי', 'פרץ', 'ביטון', 'אברהם', 'דהן', 'אזולאי', 'שפירא', 'גולן',
    'רז', 'פז', 'ברק', 'נחום', 'שלו', 'מילר', 'אדרי', 'חדד', 'בן־דוד', 'אביב',
  ];
  static const _titles = [
    'קעקוע שרוול · זרוע ימין', 'כיסוי קעקוע ישן', 'ציפור קטנה בפרק כף היד', 'כתובת בעברית על הצלע',
    'מנדלה על הכתף', 'פרח לוטוס על השוק', 'קו עדין סביב האצבע', 'דרקון על הגב',
    'שעון חול על האמה', 'פורטרט ריאליסטי', 'עיצוב גיאומטרי על הזרוע', 'ציטוט על הצוואר',
  ];
  static const _sources = ['instagram', 'whatsapp', 'walk-in', 'tiktok', 'referral', 'google', 'website', 'facebook'];
  static const _methods = ['bit', 'cash', 'bank_transfer', 'paybox', 'credit_card'];
  static const _reasons = ['security_alert', 'cancel_request', 'slot_conflict', 'consultation_alert'];
  static const _customerSays = [
    'היי, אשמח לקבוע תור לקעקוע',
    'יש לי רעיון לקעקוע על הזרוע, כמה זה יעלה?',
    'שלחתי את הקבלה על המקדמה',
    'אפשר להזיז את התור לשבוע הבא?',
    'תודה רבה, היה מושלם!',
    'מתי יש מקום פנוי החודש?',
  ];
  static const _botSays = [
    'שלום! אני העוזר של הסטודיו. איפה תרצו את הקעקוע?',
    'מעולה, אפשר לשלוח תמונת השראה?',
    'קיבלתי, אבדוק זמינות ואחזור אליכם.',
    'הנה הקישור להצהרת הבריאות.',
  ];

  int _int(String key, int fallback) => (spec[key] as num?)?.toInt() ?? fallback;
  double _share(String key, double fallback) => (spec[key] as num?)?.toDouble() ?? fallback;

  /// The files, keyed by their path under `assets/mock/`.
  Map<String, Object?> build() {
    final rnd = Random(_int('seed', 1));
    final out = <String, Object?>{};

    final team = _team(rnd);
    final staffIds = [ownerId, for (final m in team) m['id'] as String];
    final staffNames = {ownerId: ownerName, for (final m in team) m['id'] as String: m['name'] as String};
    out['staff/team.json'] = team;
    out['google_calendar/connected.json'] = switch (spec['calendarConnected']) {
      'none' => <Object>[],
      'all' => [for (final id in staffIds) {'staffId': id}],
      _ => [
        {'staffId': ownerId},
      ],
    };

    final range = (spec['projects'] as List?)?.map((e) => (e as num).toInt()).toList() ?? const [0, 3];
    final customers = <Map<String, dynamic>>[];
    final overviews = <String, Object?>{};
    final chats = <Map<String, dynamic>>[];
    final chatCount = _int('chats', 0);
    final total = _int('customers', 0);

    for (var i = 0; i < total; i++) {
      final id = 'cust-${i + 1}';
      final name = '${_first[i % _first.length]} ${_last[(i ~/ _first.length + i * 3) % _last.length]}';
      final phone = _phone(i);
      final chatId = i < chatCount ? 'g${i + 1}' : null;
      final projectCount = range[0] + (range[1] > range[0] ? rnd.nextInt(range[1] - range[0] + 1) : 0);
      final projects = [
        for (var k = 0; k < projectCount; k++)
          _project(rnd, id: id, k: k, customer: name, phone: phone, chatId: chatId, staffIds: staffIds, staffNames: staffNames),
      ];
      customers.add(_customer(rnd, i, id: id, name: name, phone: phone, chatId: chatId, projects: projects));
      if (projects.isNotEmpty) overviews[id] = _overview(chatId, projects, rnd);
      if (chatId != null) chats.add(_chat(rnd, i, chatId: chatId, customerId: id, name: name, phone: phone, out: out));
    }

    if (spec['edge'] == true) customers.addAll(_edgeCustomers(total));

    out['customers/list.json'] = {'items': customers, 'nextCursor': null};
    out['customers/overviews.json'] = overviews;
    out['conversations/list.json'] = chats;
    out['notifications/list.json'] = {'items': _notifications(rnd, chats, customers), 'nextCursor': null};
    return out;
  }

  // ── notifications ──

  static const _systemNotifications = [
    ('נקבע תור חדש', 'נקבע תור עבור {name} לתאריך 14.12.2026 בשעה 16:00', 'success', '/calendar'),
    ('עדכון תור', 'התור של {name} בוטל על ידי הלקוח. המשבצת התפנתה ביומן.', 'warning', '/calendar'),
    ('סוכן ה-AI הופעל', 'הבוט חזר לפעילות ומשיב ללקוחות בוואטסאפ.', 'info', '/settings/ai'),
    ('סשנים שלא נסגרו', 'סשן של {name} הסתיים ועדיין לא נסגר עם מחיר סופי.', 'warning', '/calendar'),
    ('שליחת הודעה נכשלה', 'ההודעה ל{name} לא נשלחה: חלון השיחה בוואטסאפ נסגר.', 'error', null),
    ('עדכון תור', 'התור של {name} אושר.', 'info', '/calendar'),
  ];

  /// Newest first. Each conversation with unread messages is one unread WhatsApp notification (the server keeps one per message;
  /// one per conversation is enough for the list to look alive), then system notifications spread over the last days.
  List<Map<String, dynamic>> _notifications(Random rnd, List<Map<String, dynamic>> chats, List<Map<String, dynamic>> customers) {
    final items = <Map<String, dynamic>>[];
    for (final c in chats) {
      final unread = (c['unreadCount'] as int?) ?? 0;
      if (unread == 0) continue;
      items.add({
        'id': 'n-w-${c['id']}',
        'title': c['customerName'],
        'message': c['lastMessagePreview'],
        'type': 'info',
        'kind': 'whatsapp_message',
        'read': false,
        'link': '/conversations/${c['id']}',
        'createdAt': c['lastMessageAt'],
      });
    }
    final system = _int('notifications', chats.isEmpty ? 0 : 4);
    for (var i = 0; i < system; i++) {
      final t = _systemNotifications[(i + rnd.nextInt(3)) % _systemNotifications.length];
      final name = customers.isEmpty ? 'לקוח' : customers[rnd.nextInt(customers.length)]['name'] ?? 'לקוח';
      items.add({
        'id': 'n-s-${i + 1}',
        'title': t.$1,
        'message': t.$2.replaceAll('{name}', '$name'),
        'type': t.$3,
        'kind': 'system',
        'read': i >= 2 && rnd.nextDouble() < 0.6,
        'link': t.$4,
        'createdAt': '@now-${20 + i * 95 + rnd.nextInt(60)}m',
      });
    }
    // A few conversations that were answered long ago leave read WhatsApp notifications behind.
    if (chats.isNotEmpty) {
      for (final c in chats.where((c) => ((c['unreadCount'] as int?) ?? 0) == 0).take(3 + system ~/ 4)) {
        items.add({
          'id': 'n-w-${c['id']}',
          'title': c['customerName'],
          'message': c['lastMessagePreview'],
          'type': 'info',
          'kind': 'whatsapp_message',
          'read': true,
          'link': '/conversations/${c['id']}',
          'createdAt': c['lastMessageAt'],
        });
      }
    }
    return items;
  }

  String _phone(int i) => '05${const [0, 2, 3, 4, 5][i % 5]}-${100 + (i * 37) % 900}-${1000 + (i * 7919) % 9000}';

  // ── team ──

  List<Map<String, dynamic>> _team(Random rnd) {
    final n = _int('team', 0);
    final inactive = _int('inactiveMembers', 0);
    final pending = _int('pendingInvites', 0);
    final soon = DateTime.now().add(const Duration(days: 5)).toUtc().toIso8601String();
    return [
      for (var i = 0; i < n; i++)
        () {
          final isPending = i >= n - pending;
          final isInactive = !isPending && i >= n - pending - inactive;
          final days = i.isEven ? 4 : 5;
          return <String, dynamic>{
            'active': !isInactive,
            'bio': null,
            'avatarUrl': null,
            'invitePending': isPending,
            'inviteExpiresAt': isPending ? soon : null,
            'createdAt': '2026-01-01T09:00:00.000Z',
            'id': 'mock-staff-${i + 2}',
            'name': '${_first[(i * 4 + 3) % _first.length]} ${_last[(i * 5 + 1) % _last.length]}',
            'email': 'member${i + 2}@inkmindtattoos.com',
            'phone': isPending ? null : '05${const [2, 4, 3][i % 3]}-${111 + i * 13}-${2233 + i * 101}',
            'role': i == 0 ? 'admin' : 'staff',
            'portfolioUrl': isPending ? null : 'https://inkmindtattoos.com',
            'workHours': isPending
                ? <Object>[]
                : [for (var d = 0; d < days; d++) {'dayOfWeek': d, 'startTime': '11:00', 'endTime': '19:00'}],
          };
        }(),
    ];
  }

  // ── customers, projects, money ──

  Map<String, dynamic> _customer(Random rnd, int i, {required String id, required String name, required String phone, required String? chatId, required List<Map<String, dynamic>> projects}) {
    final stages = {for (final p in projects) p['stage']};
    final lifecycle = projects.isEmpty
        ? (i.isEven ? 'lead' : 'prospect')
        : stages.contains('in_progress') || stages.contains('booked')
        ? 'client'
        : stages.contains('completed')
        ? 'returning'
        : 'dormant';
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': i % 3 == 0 ? null : 'customer$i@example.com',
      'source': _sources[i % _sources.length],
      'isVip': i % 11 == 0,
      'chatId': chatId,
      'createdAt': '@now-${30 + (i * 13) % 700}d',
      'updatedAt': '@now-${1 + i % 60}d',
      'lifecycle': lifecycle,
      'healthDeclarationSigned': projects.isNotEmpty,
      'healthDeclarationDate': projects.isNotEmpty ? '@now-${20 + i % 300}d' : null,
      'healthDeclarationUrl': null,
      'allergies': null,
      'medicalNotes': null,
      'healthDeclarationAnswers': null,
    };
  }

  List<Map<String, dynamic>> _edgeCustomers(int after) {
    Map<String, dynamic> c(int n, String? name, String? phone, {String? email, bool vip = false}) => {
      'id': 'cust-edge-$n',
      'name': name,
      'phone': phone,
      'email': email,
      'source': 'unknown',
      'isVip': vip,
      'chatId': null,
      'createdAt': '@now-${n * 3}d',
      'updatedAt': '@now-${n}h',
      'lifecycle': 'lead',
      'healthDeclarationSigned': false,
      'healthDeclarationDate': null,
      'healthDeclarationUrl': null,
      'allergies': null,
      'medicalNotes': null,
      'healthDeclarationAnswers': null,
    };
    return [
      c(1, null, '050-000-0001'),
      c(2, 'אנסטסיה־קתרין ואן דר בורגן־פרנקנשטיין מהעיר העתיקה של ירושלים ומה שמסביב', '050-000-0002', vip: true),
      c(3, 'Jonathan Smith-Williams', '050-000-0003', email: 'jon@example.com'),
      c(4, 'דניאל 🐉🔥', '050-000-0004'),
      c(5, 'Noa בן-דוד (NYC)', '050-000-0005'),
      c(6, 'מספר בינלאומי', '+972-50-999-8877', email: 'very.long.email.address.for.testing.overflow@subdomain.example-company.co.il'),
    ];
  }

  Map<String, dynamic> _project(
    Random rnd, {
    required String id,
    required int k,
    required String customer,
    required String phone,
    required String? chatId,
    required List<String> staffIds,
    required Map<String, String> staffNames,
  }) {
    const stages = ['inquiry', 'consultation_scheduled', 'consultation_done', 'quoted', 'booked', 'in_progress', 'in_progress', 'completed', 'completed', 'lost'];
    final stage = stages[rnd.nextInt(stages.length)];
    final staff = staffIds[rnd.nextInt(staffIds.length)];
    final quoted = const {'quoted', 'booked', 'in_progress', 'completed'}.contains(stage);
    final min = (4 + rnd.nextInt(16)) * 100;
    final estimated = 1 + rnd.nextInt(4);
    final running = stage == 'booked' || stage == 'in_progress';
    final owes = running && rnd.nextDouble() < _share('unpaid', 0.2);
    final done = switch (stage) {
      'completed' => estimated,
      'in_progress' => 1 + rnd.nextInt(estimated),
      _ => 0,
    };
    return {
      'projectId': 'p-$id-${k + 1}',
      'title': _titles[rnd.nextInt(_titles.length)],
      'stage': stage,
      'stageChangedAt': '@now-${1 + rnd.nextInt(90)}d',
      'customerId': id,
      'customerName': customer,
      'customerPhone': phone,
      'source': 'whatsapp',
      'conversationId': chatId,
      'staffId': staff,
      'staffName': staffNames[staff],
      'quoteMin': quoted ? min : null,
      'quoteMax': quoted ? min + 300 : null,
      'nextAppointmentAt': running ? '@now+${1 + rnd.nextInt(20)}d' : null,
      'sessionsDone': done,
      'estimatedSessions': stage == 'inquiry' || stage == 'lost' ? null : estimated,
      'lastSessionAt': done > 0 ? '@now-${5 + rnd.nextInt(200)}d' : null,
      'lostReason': stage == 'lost' ? 'price' : null,
      'lostNote': null,
      'due': owes ? (3 + rnd.nextInt(8)) * 100 : 0,
      'credit': 0,
      'awaitingClose': null,
    };
  }

  Map<String, dynamic> _overview(String? chatId, List<Map<String, dynamic>> projects, Random rnd) {
    final payments = <Map<String, dynamic>>[];
    var paid = 0;
    var awaiting = 0;
    var due = 0;
    Map<String, dynamic> pay(Map<String, dynamic> p, String kind, int amount, String status) {
      final n = payments.length + 1;
      return {
        'id': 'pay-${p['projectId']}-$n',
        'appointmentId': null,
        'kind': kind,
        'method': _methods[rnd.nextInt(_methods.length)],
        'amount': amount,
        'status': status,
        'receivedAt': status == 'verified' ? '@now-${10 + rnd.nextInt(200)}d' : null,
        'createdAt': '@now-${status == 'verified' ? 10 + rnd.nextInt(200) : 1 + rnd.nextInt(3)}d',
        'projectId': p['projectId'],
        'projectTitle': p['title'],
      };
    }

    for (final p in projects) {
      final stage = p['stage'];
      due += p['due'] as int;
      if (const {'booked', 'in_progress', 'completed'}.contains(stage)) {
        payments.add(pay(p, 'deposit', 300, 'verified'));
        paid += 300;
      }
      if (stage == 'in_progress' || stage == 'completed') {
        final amount = ((p['quoteMin'] as int? ?? 600) ~/ 2);
        payments.add(pay(p, 'payment', amount, 'verified'));
        paid += amount;
      }
      if ((p['due'] as int) > 0) {
        payments.add(pay(p, 'payment', 350, 'pending_verification'));
        awaiting += 350;
      }
    }
    return {
      'conversationId': chatId,
      'projects': projects,
      'payments': payments,
      'totals': {'paid': paid, 'due': due, 'credit': 0, 'awaitingVerification': awaiting},
    };
  }

  // ── conversations ──

  Map<String, dynamic> _chat(Random rnd, int i, {required String chatId, required String customerId, required String name, required String phone, required Map<String, Object?> out}) {
    final r = rnd.nextDouble();
    final attention = _share('attention', 0.15);
    final deposits = _share('depositsPending', 0.1);
    String status;
    String state;
    String? reason;
    if (r < attention) {
      status = 'escalated';
      state = const ['WANTS_TO_BOOK', 'AWAITING_APPOINTMENT', 'AWAIT_HEALTH_NOTICE'][rnd.nextInt(3)];
      reason = _reasons[rnd.nextInt(_reasons.length)];
    } else if (r < attention + deposits) {
      status = 'staff_handling';
      state = 'AWAIT_PAYMENT';
    } else if (r < attention + deposits + 0.15) {
      status = 'closed';
      state = 'COMPLETED';
    } else if (r < attention + deposits + 0.3) {
      status = 'staff_handling';
      state = 'AWAIT_PRICE_OFFER';
    } else {
      status = 'bot_active';
      state = const ['COLLECTING_INFO', 'AWAITING_APPOINTMENT', 'WANTS_TO_BOOK', 'NEW', 'PROJECT_IN_PROGRESS'][rnd.nextInt(5)];
    }
    final lastSender = switch (status) {
      'bot_active' => 'ai_bot',
      'closed' => 'staff',
      _ => 'customer',
    };
    final minutes = 3 + i * 17 + rnd.nextInt(10);
    final unread = lastSender == 'customer' && status != 'closed' ? 1 + rnd.nextInt(status == 'escalated' ? 5 : 3) : 0;

    final lines = <(String, String)>[
      ('customer', _customerSays[rnd.nextInt(_customerSays.length)]),
      ('ai_bot', _botSays[rnd.nextInt(_botSays.length)]),
      (lastSender, switch (lastSender) {
        'ai_bot' => _botSays[rnd.nextInt(_botSays.length)],
        'staff' => 'היה כיף! נתראה בטאץ׳ אפ.',
        _ => _customerSays[rnd.nextInt(_customerSays.length)],
      }),
    ];
    final messages = [
      for (var m = 0; m < lines.length; m++)
        {
          'id': 'm-$chatId-$m',
          'direction': lines[m].$1 == 'customer' ? 'inbound' : 'outbound',
          'senderType': lines[m].$1,
          'senderStaffId': lines[m].$1 == 'staff' ? 'st-mock' : null,
          'senderStaffName': lines[m].$1 == 'staff' ? 'נועה' : null,
          'type': 'text',
          'body': lines[m].$2,
          'mediaUrl': null,
          'status': lines[m].$1 == 'customer' ? null : 'read',
          'timestamp': '@now-${minutes + (lines.length - 1 - m) * 4}m',
          'replyToWamid': null,
          'errorDetail': null,
          'seen': lines[m].$1 != 'customer' || m < lines.length - 1 || unread == 0,
          'mediaCategory': null,
          'whatsappMessageId': 'wamid.$chatId-$m',
          'appointmentId': null,
        },
    ];
    out['conversations/messages/$chatId.json'] = {'messages': messages, 'hasMore': false};

    if (state == 'AWAIT_PAYMENT') {
      out['conversations/appointments/$chatId.json'] = {
        'summary': {
          'id': 'a-$chatId',
          'status': 'confirmed',
          'type': 'tattoo',
          'tattooDescription': _titles[rnd.nextInt(_titles.length)],
          'staffName': ownerName,
          'date': 'ה׳ ${1 + rnd.nextInt(28)}.${1 + rnd.nextInt(12)}',
          'timeSlot': '${10 + rnd.nextInt(7)}:00',
          'durationMinutes': 120,
          'priceMinIls': 600,
          'priceMaxIls': 800,
          'depositAmount': 300,
          'depositPaid': false,
          'slotConfirmed': false,
          'healthDeclarationSigned': true,
          'healthDeclarationDate': '@now-3d',
          'healthDeclarationFileUrl': null,
          'medicalNotes': null,
          'healthDeclarationAnswers': null,
          'allergies': null,
          'paymentReceiptUrl': null,
          'referenceImages': <Object>[],
          'createdAt': '@now-2d',
        },
      };
    }

    return {
      'id': chatId,
      'customerId': customerId,
      'customerName': name,
      'customerPhone': phone,
      'customerSource': 'whatsapp',
      'status': status,
      'state': state,
      'staffCallReason': reason,
      'staffCallDetails': null,
      'control': 'bot',
      'botLevelOverride': null,
      'lastMessageAt': '@now-${minutes}m',
      'lastMessagePreview': lines.last.$2,
      'lastMessageSender': lastSender,
      'windowExpiresAt': status == 'closed' ? '@now-2h' : '@now+${2 + rnd.nextInt(20)}h',
      'unreadCount': unread,
      'botTurnPhase': null,
    };
  }
}
