/// The customers routes of the offline (mock) API: list with search, sort and paging, one customer, create, edit, the
/// blacklist and the customer card's overview. State lives for the life of the app, so an added, edited or
/// blacklisted customer shows up in the list.
///
/// The seed is `assets/mock/customers/list.json`; `overviews.json` holds the card's projects and money per customer.
class CustomersMock {
  CustomersMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  final Map<String, Map<String, dynamic>> _customers = {};
  Map<String, dynamic> _overviews = {};
  Future<void>? _loading;
  var _seq = 0;

  /// One load, which every call waits for: a request that arrives while the seed is still being read must not find the
  /// store half empty.
  Future<void> _load() => _loading ??= _read();

  Future<void> _read() async {
    final items = ((await _fresh('customers/list.json') as Map<String, dynamic>)['items'] as List).cast<Map<String, dynamic>>();
    final now = DateTime.now();
    for (var i = 0; i < items.length; i++) {
      // The seed keeps its order under "recent first": each customer was touched a minute before the previous one.
      items[i]['updatedAt'] = now.subtract(Duration(days: 1, minutes: i)).toUtc().toIso8601String();
      // Seeds written before the blacklist have no mark.
      items[i].putIfAbsent('blacklist', () => null);
      _customers[items[i]['id'] as String] = items[i];
    }
    _overviews = Map<String, dynamic>.from(await _fresh('customers/overviews.json') as Map);
  }

  /// The blacklist mark of a customer as the server puts it on a decision card (`{reason, note}`), or null.
  Future<Map<String, dynamic>?> markOf(Object? customerId) async {
    await _load();
    final mark = _customers[customerId]?['blacklist'] as Map<String, dynamic>?;
    return mark == null ? null : {'reason': mark['reason'], 'note': mark['note']};
  }

  /// Answers one of the customers routes (`customers.list`, `customers.get`, ...). Throws [CustomersMockProblem] for an error answer.
  Future<Object?> handle(String name, Map<String, dynamic> body, Map<String, String> params) async {
    await _load();
    switch (name) {
      case 'customers.list':
        final q = (params['q.q'] ?? '').trim().toLowerCase();
        final marked = params['q.blacklisted'];
        final rows = [
          for (final c in _customers.values)
            if (_matches(c, q) && (marked == null || (c['blacklist'] != null) == (marked == 'true'))) c,
        ];
        if (marked == 'true') {
          // The newest mark first, as the server lists them.
          rows.sort((a, b) => '${(b['blacklist'] as Map)['since']}'.compareTo('${(a['blacklist'] as Map)['since']}'));
        } else if (params['q.sort'] == 'name') {
          // Hebrew order, customers without a name last.
          rows.sort((a, b) => '${a['name'] ?? '￿'}'.compareTo('${b['name'] ?? '￿'}'));
        } else {
          rows.sort((a, b) => (b['updatedAt'] as String).compareTo(a['updatedAt'] as String));
        }
        final limit = int.tryParse(params['q.limit'] ?? '') ?? 100;
        final offset = int.tryParse(params['q.cursor'] ?? '') ?? 0;
        return {'items': rows.skip(offset).take(limit).toList(), 'nextCursor': offset + limit < rows.length ? '${offset + limit}' : null};
      case 'customers.get':
        return _customers[params['id']] ?? (throw CustomersMockProblem('customer_not_found'));
      case 'customers.overview':
        final c = _customers[params['id']] ?? (throw CustomersMockProblem('customer_not_found'));
        final seeded = _overviews[c['id']];
        if (seeded != null) return seeded;
        return {
          'conversationId': c['chatId'],
          'projects': <Object>[],
          'payments': <Object>[],
          'totals': {'paid': 0, 'due': 0, 'credit': 0, 'awaitingVerification': 0},
        };
      case 'customers.create':
        final phone = '${body['phone'] ?? ''}'.trim();
        if (phone.isEmpty) throw CustomersMockProblem('validation_phone');
        if (_byPhone(phone) != null) throw CustomersMockProblem('phone_taken');
        final now = DateTime.now().toUtc().toIso8601String();
        final id = 'cust-new-${++_seq}';
        final c = <String, dynamic>{
          'id': id,
          'name': _text(body['name']),
          'phone': phone,
          'email': _text(body['email']),
          'source': _text(body['source']),
          'isVip': body['isVip'] == true,
          'chatId': null,
          'createdAt': now,
          'updatedAt': now,
          'lifecycle': 'lead',
          'healthDeclarationSigned': false,
          'healthDeclarationDate': null,
          'healthDeclarationUrl': null,
          'allergies': null,
          'medicalNotes': null,
          'healthDeclarationAnswers': null,
          'blacklist': null,
        };
        _customers[id] = c;
        return c;
      case 'customers.blacklist':
        final c = _customers[params['id']] ?? (throw CustomersMockProblem('customer_not_found'));
        final note = _text(body['note']);
        if (body['reason'] == 'other' && note == null) throw CustomersMockProblem('blacklist_note_required');
        final before = c['blacklist'] as Map<String, dynamic>?;
        // Changing the reason keeps who marked and when.
        c['blacklist'] = {
          'reason': body['reason'],
          'note': note,
          'since': before?['since'] ?? DateTime.now().toUtc().toIso8601String(),
          'by': before?['by'] ?? 'staff',
          'staffId': before == null ? 'mock-staff-owner' : before['staffId'],
          'staffName': before == null ? 'רואי חיילי' : before['staffName'],
        };
        return c;
      case 'customers.unblacklist':
        final c = _customers[params['id']] ?? (throw CustomersMockProblem('customer_not_found'));
        c['blacklist'] = null;
        return c;
      case 'customers.update':
        final c = _customers[params['id']] ?? (throw CustomersMockProblem('customer_not_found'));
        if (body.containsKey('phone')) {
          final phone = '${body['phone']}'.trim();
          if (phone.isEmpty) throw CustomersMockProblem('validation_phone');
          final other = _byPhone(phone);
          if (other != null && other['id'] != c['id']) throw CustomersMockProblem('phone_taken');
          c['phone'] = phone;
        }
        // Only the fields sent change; empty text clears a field.
        for (final k in ['name', 'email', 'source']) {
          if (body.containsKey(k)) c[k] = _text(body[k]);
        }
        if (body['isVip'] is bool) c['isVip'] = body['isVip'];
        c['updatedAt'] = DateTime.now().toUtc().toIso8601String();
        return c;
    }
    throw StateError('Unknown customers mock handler: $name');
  }

  Map<String, dynamic>? _byPhone(String phone) {
    final digits = _digits(phone);
    for (final c in _customers.values) {
      if (_digits('${c['phone']}') == digits) return c;
    }
    return null;
  }

  /// `+972501234567`, `0501234567` and `050-123-4567` are the same number.
  static String _digits(String phone) {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    return d.startsWith('972') ? '0${d.substring(3)}' : d;
  }

  static String? _text(Object? v) {
    final s = v is String ? v.trim() : '';
    return s.isEmpty ? null : s;
  }

  bool _matches(Map<String, dynamic> c, String q) {
    if (q.isEmpty) return true;
    if ('${c['name'] ?? ''}'.toLowerCase().contains(q) || '${c['email'] ?? ''}'.toLowerCase().contains(q)) return true;
    final digits = _digits(q);
    return digits.isNotEmpty && _digits('${c['phone']}').contains(digits);
  }
}

/// An error answer: [file] names `assets/mock/errors/<file>.json`.
class CustomersMockProblem implements Exception {
  CustomersMockProblem(this.file);
  final String file;
}
