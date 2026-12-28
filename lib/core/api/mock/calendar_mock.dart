import 'projects_mock.dart';

/// The calendar routes of the offline (mock) API: appointments (list, get, create, edit, close a session, Google sync),
/// time blocks and closures. State lives for the life of the app, so a change shows up the next time the screen loads.
///
/// The seed is `assets/mock/calendar/*.json`; days are given as a week offset from the current week plus a weekday
/// (0 = Sunday), so the demo always has appointments around today.
class CalendarMock {
  CalendarMock(this._fresh, this._projects);

  /// Reads a data file (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  /// The projects mock: its appointments appear here under their real project, and closing or moving one here is
  /// written back to it, so the board and the calendar always agree.
  final ProjectsMock _projects;

  final Map<String, Map<String, dynamic>> _appointments = {};
  final Map<String, Map<String, dynamic>> _blocks = {};
  final List<Map<String, dynamic>> _closures = [];
  Map<String, Map<String, dynamic>> _staffNames = {};
  Future<void>? _loading;
  var _seq = 0;

  static DateTime _sunday() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day - n.weekday % 7);
  }

  static DateTime _at(Map<String, dynamic> s, String time) {
    final base = _sunday();
    final d = DateTime(base.year, base.month, base.day + (s['week'] as int) * 7 + (s['dow'] as int));
    return DateTime(d.year, d.month, d.day, int.parse(time.substring(0, 2)), int.parse(time.substring(3, 5)));
  }

  static String _iso(DateTime local) => local.toUtc().toIso8601String();

  /// One load, which every call waits for: a second request that arrives while the seed is still being read (an
  /// appointment opened by its id while the calendar loads) must not find the store half empty.
  Future<void> _load(Map<String, String> staffNames) => _loading ??= _read(staffNames);

  Future<void> _read(Map<String, String> staffNames) async {
    _staffNames = {for (final e in staffNames.entries) e.key: {'name': e.value}};
    for (final s in (await _fresh('calendar/appointments.json') as List).cast<Map<String, dynamic>>()) {
      final start = _at(s, s['time'] as String);
      _appointments[s['id'] as String] = _dto(
        id: s['id'] as String,
        customerId: s['customerId'] as String,
        staffId: s['staffId'] as String?,
        start: start,
        minutes: s['minutes'] as int,
        kind: s['kind'] as String,
        status: s['status'] as String,
        style: s['style'] as String?,
        priceMin: s['priceMin'] as int?,
        priceMax: s['priceMax'] as int?,
        finalPrice: s['finalPrice'] as int?,
        deposit: s['deposit'] as int?,
        hasDeposit: s['hasDeposit'] == true,
        chatId: s['chatId'] as String?,
        notes: s['notes'] as String?,
        isException: s['isException'] == true,
        bot: s['bot'] == true,
        health: s['healthSigned'] == true,
        sync: s['sync'] as String?,
        sessionNumber: s['sessionNumber'] as int?,
        sessionCount: s['sessionCount'] as int?,
      );
    }
    // The projects' own appointments, under their real project (the calendar's seed keeps its own ids, so none collide).
    await _projects.ensureLoaded();
    for (final s in _projects.calendarSeeds()) {
      final id = s['id'] as String;
      if (_appointments.containsKey(id)) continue;
      _appointments[id] = _dto(
        id: id,
        projectId: s['projectId'] as String,
        customerId: s['customerId'] as String,
        chatId: s['chatId'] as String?,
        staffId: s['staffId'] as String?,
        start: s['start'] as DateTime,
        minutes: s['minutes'] as int,
        kind: s['kind'] as String,
        status: s['status'] as String,
        style: s['style'] as String?,
        priceMin: s['priceMin'] as int?,
        priceMax: s['priceMax'] as int?,
        finalPrice: s['finalPrice'] as int?,
        deposit: s['deposit'] as int?,
        hasDeposit: s['hasDeposit'] == true,
        sessionNumber: s['sessionNumber'] as int?,
        sessionCount: s['sessionCount'] as int?,
      );
    }
    for (final b in (await _fresh('calendar/time_blocks.json') as List).cast<Map<String, dynamic>>()) {
      _blocks[b['id'] as String] = {
        'id': b['id'],
        'staffId': b['staffId'],
        'startTime': _iso(_at(b, b['from'] as String)),
        'endTime': _iso(_at(b, b['to'] as String)),
        'reason': b['reason'],
        'createdById': null,
        'createdAt': _iso(DateTime.now()),
        'conflictingAppointments': 0,
      };
    }
    for (final id in _blocks.keys) {
      _recount(id);
    }
  }

  Map<String, dynamic> _dto({
    required String id,
    required String customerId,
    required String? staffId,
    required DateTime start,
    required int minutes,
    required String kind,
    required String status,
    String? projectId,
    String? style,
    int? priceMin,
    int? priceMax,
    int? finalPrice,
    bool chargeWaived = false,
    int? deposit,
    bool hasDeposit = false,
    String? chatId,
    String? notes,
    bool isException = false,
    bool bot = false,
    bool health = false,
    String? sync,
    int? sessionNumber,
    int? sessionCount,
  }) => {
    'id': id,
    'projectId': projectId ?? 'proj-$id',
    'kind': kind,
    'projectPosition': sessionNumber == null ? null : {'sessionNumber': sessionNumber, 'sessionCount': sessionCount ?? sessionNumber, 'hasConsultation': false, 'appointmentCount': sessionCount ?? 1},
    'projectBalance': null,
    'customerId': customerId,
    'chatId': chatId,
    'staffId': staffId,
    'startTime': _iso(start),
    'durationMinutes': minutes,
    'status': status,
    'createdAt': _iso(DateTime.now()),
    'leadName': null,
    'participant': null,
    'leadPhone': null,
    'staffName': _staffNames[staffId]?['name'],
    'style': style,
    'priceMin': priceMin,
    'priceMax': priceMax,
    'finalPrice': finalPrice,
    'chargeWaived': chargeWaived,
    'depositAmount': deposit,
    'hasDeposit': hasDeposit,
    'slotConfirmed': status == 'confirmed',
    'notes': notes,
    'isException': isException,
    'source': bot ? 'ai_bot' : 'staff_manual',
    'referenceImages': <String>[],
    'paymentReceiptUrl': null,
    'healthDeclarationSigned': health,
    'healthDeclarationDate': null,
    'healthDeclarationFileUrl': null,
    'medicalNotes': null,
    'healthDeclarationAnswers': null,
    'allergies': null,
    'googleSyncStatus': sync,
    'googleEventId': null,
  };

  void _recount(String blockId) {
    final b = _blocks[blockId]!;
    final s = DateTime.parse(b['startTime'] as String);
    final e = DateTime.parse(b['endTime'] as String);
    b['conflictingAppointments'] = _appointments.values.where((a) {
      if (a['staffId'] != b['staffId'] || (a['status'] != 'pending' && a['status'] != 'confirmed')) return false;
      final as = DateTime.parse(a['startTime'] as String);
      final ae = as.add(Duration(minutes: a['durationMinutes'] as int));
      return as.isBefore(e) && ae.isAfter(s);
    }).length;
  }

  /// The artist already has an open appointment or a time block over [start]..+[minutes] (as the server's `slot_taken`).
  bool _busy(String staffId, DateTime start, int minutes, {required String ignoreId}) {
    final end = start.add(Duration(minutes: minutes));
    bool over(String from, DateTime to) => DateTime.parse(from).isBefore(end) && to.isAfter(start);
    return _appointments.values.any((a) =>
            a['id'] != ignoreId &&
            a['staffId'] == staffId &&
            (a['status'] == 'pending' || a['status'] == 'confirmed') &&
            over(a['startTime'] as String, DateTime.parse(a['startTime'] as String).add(Duration(minutes: a['durationMinutes'] as int)))) ||
        _blocks.values.any((b) => b['staffId'] == staffId && over(b['startTime'] as String, DateTime.parse(b['endTime'] as String)));
  }

  /// The project's open appointments that are still ahead and not yet with [staffId]: what goes along when it changes hands.
  List<Map<String, dynamic>> _openOf(String projectId, String staffId) => [
    for (final a in _appointments.values)
      if (a['projectId'] == projectId &&
          a['staffId'] != staffId &&
          (a['status'] == 'pending' || a['status'] == 'confirmed') &&
          DateTime.parse(a['startTime'] as String).isAfter(DateTime.now()))
        a,
  ];

  Future<void> ensureLoaded(Map<String, String> staffNames) => _load(staffNames);

  /// A project is about to go to [staffId] with its open appointments: refused (409) when they are not free for one of
  /// them, as the server refuses all or none. Nothing changes here.
  void checkProjectMove(String projectId, String staffId) {
    for (final a in _openOf(projectId, staffId)) {
      if (a['isException'] != true && _busy(staffId, DateTime.parse(a['startTime'] as String), a['durationMinutes'] as int, ignoreId: a['id'] as String)) {
        throw CalendarMockProblem('artist_not_available');
      }
    }
  }

  /// The project went to [staffId]: its open appointments follow. Returns their ids.
  List<String> moveProjectTo(String projectId, String staffId, {required bool asException}) {
    final moved = _openOf(projectId, staffId);
    for (final a in moved) {
      if (asException && _busy(staffId, DateTime.parse(a['startTime'] as String), a['durationMinutes'] as int, ignoreId: a['id'] as String)) a['isException'] = true;
      a['staffId'] = staffId;
      a['staffName'] = _staffNames[staffId]?['name'];
      if (a['googleSyncStatus'] == 'synced') a['googleSyncStatus'] = 'pending';
    }
    _blocks.keys.toList().forEach(_recount);
    return [for (final a in moved) a['id'] as String];
  }

  /// Answers one of the calendar routes. [staffNames] maps a staff id to the name the adapter knows. Throws [CalendarMockProblem] for an error answer.
  Future<Object?> handle(String name, Object? template, Map<String, dynamic> body, Map<String, String> params, Map<String, String> staffNames) async {
    await _load(staffNames);
    Map<String, dynamic> byId() => _appointments[params['id']] ?? (throw CalendarMockProblem('not_found'));
    switch (name) {
      case 'cal.list':
        final from = DateTime.tryParse(params['q.from'] ?? '');
        final to = DateTime.tryParse(params['q.to'] ?? '');
        final rows = [
          for (final a in _appointments.values)
            if ((from == null || !DateTime.parse(a['startTime'] as String).isBefore(from)) &&
                (to == null || DateTime.parse(a['startTime'] as String).isBefore(to)) &&
                (params['q.staffId'] == null || a['staffId'] == params['q.staffId']) &&
                (params['q.customerId'] == null || a['customerId'] == params['q.customerId']) &&
                (params['q.projectId'] == null || a['projectId'] == params['q.projectId']))
              a,
        ]..sort((a, b) => (a['startTime'] as String).compareTo(b['startTime'] as String));
        return rows;
      case 'cal.get':
        return byId();
      case 'cal.create':
        final id = 'ap-new-${++_seq}';
        final status = (body['status'] as String?) ?? 'pending';
        final kind = (body['kind'] as String?) ?? 'session';
        final start = DateTime.parse(body['startTime'] as String).toLocal();
        // Filed under the project it continues (the server's `projectId`): the project's stage and sessions follow.
        final projectId = body['projectId'] as String?;
        final position = projectId == null ? null : _projects.addCalendarAppointment(projectId, id: id, kind: kind, status: status, start: start);
        _appointments[id] = _dto(
          id: id,
          projectId: projectId,
          sessionNumber: position?.number,
          sessionCount: position?.count,
          customerId: body['customerId'] as String,
          staffId: body['staffId'] as String?,
          start: start,
          minutes: (body['durationMinutes'] as int?) ?? 60,
          kind: kind,
          status: status,
          style: body['tattooDescription'] as String?,
          priceMin: body['priceMin'] as int?,
          priceMax: body['priceMax'] as int?,
          deposit: body['depositAmount'] as int?,
          hasDeposit: body['depositPaid'] == true,
          notes: body['notes'] as String?,
          isException: body['allowException'] == true,
        );
        _blocks.keys.toList().forEach(_recount);
        return _appointments[id];
      case 'cal.update':
        final a = byId();
        if (body['status'] is String) a['status'] = body['status'];
        if (body['status'] == 'confirmed') a['slotConfirmed'] = true;
        if (body['startTime'] is String) a['startTime'] = _iso(DateTime.parse(body['startTime'] as String).toLocal());
        if (body['allowException'] == true) a['isException'] = true;
        if (body['staffId'] is String) {
          a['staffId'] = body['staffId'];
          a['staffName'] = _staffNames[body['staffId']]?['name'];
        }
        for (final k in ['durationMinutes', 'priceMin', 'priceMax', 'depositAmount', 'notes']) {
          if (body.containsKey(k)) a[k] = body[k];
        }
        if (body['tattooDescription'] is String) a['style'] = body['tattooDescription'];
        if (body.containsKey('depositPaid')) a['hasDeposit'] = body['depositPaid'] == true;
        if (a['googleSyncStatus'] == 'synced') a['googleSyncStatus'] = 'pending';
        _blocks.keys.toList().forEach(_recount);
        _projects.applyCalendarChange(
          a['id'] as String,
          status: body['status'] as String?,
          start: body['startTime'] is String ? DateTime.parse(body['startTime'] as String) : null,
        );
        return a;
      case 'cal.moveArtist':
        final a = byId();
        final to = body['staffId'] as String;
        if (to == a['staffId']) throw CalendarMockProblem('artist_unchanged');
        final start = body['startTime'] is String ? DateTime.parse(body['startTime'] as String).toLocal() : DateTime.parse(a['startTime'] as String);
        final open = a['status'] == 'pending' || a['status'] == 'confirmed';
        final asked = open && start.isAfter(DateTime.now()) && a['isException'] != true && body['allowException'] != true;
        if (asked && _busy(to, start, a['durationMinutes'] as int, ignoreId: a['id'] as String)) throw CalendarMockProblem('artist_not_available');
        a['staffId'] = to;
        a['staffName'] = _staffNames[to]?['name'];
        a['startTime'] = _iso(start);
        if (body['allowException'] == true) a['isException'] = true;
        if (a['googleSyncStatus'] == 'synced') a['googleSyncStatus'] = 'pending';
        _blocks.keys.toList().forEach(_recount);
        _projects.applyCalendarChange(a['id'] as String, start: body['startTime'] is String ? start : null);
        return {
          'appointment': a,
          'projectMoved': body['moveProject'] == true && _projects.assignArtist(a['projectId'] as String, to, _staffNames[to]?['name'] as String?),
          'customerTold': body['notifyCustomer'] == false ? 'not_asked' : a['chatId'] == null ? 'no_conversation' : 'sent',
        };
      case 'cal.closeSession':
        final a = byId();
        final waived = body['chargeWaived'] == true;
        if (!waived && ((body['finalPrice'] as int?) ?? 0) <= 0) throw CalendarMockProblem('validation_price');
        a['status'] = 'completed';
        a['chargeWaived'] = waived;
        a['finalPrice'] = waived ? 0 : body['finalPrice'];
        _projects.applyCalendarChange(
          a['id'] as String,
          status: 'completed',
          chargeWaived: waived,
          finalPrice: waived ? 0 : body['finalPrice'] as int?,
          payments: [for (final x in (body['payments'] as List? ?? const <Object?>[]).cast<Map<String, dynamic>>()) x],
        );
        return template;
      case 'cal.googleSync':
        final a = byId();
        a['googleSyncStatus'] = 'synced';
        return template;
      case 'cal.blocks':
        final from = DateTime.tryParse(params['q.from'] ?? '');
        final to = DateTime.tryParse(params['q.to'] ?? '');
        return [
          for (final b in _blocks.values)
            if ((from == null || DateTime.parse(b['endTime'] as String).isAfter(from)) &&
                (to == null || DateTime.parse(b['startTime'] as String).isBefore(to)) &&
                (params['q.staffId'] == null || b['staffId'] == params['q.staffId']))
              b,
        ];
      case 'cal.createBlock':
        final id = 'tb-new-${++_seq}';
        _blocks[id] = {
          'id': id,
          'staffId': body['staffId'],
          'startTime': body['startTime'],
          'endTime': body['endTime'],
          'reason': body['reason'],
          'createdById': null,
          'createdAt': _iso(DateTime.now()),
          'conflictingAppointments': 0,
        };
        _recount(id);
        return _blocks[id];
      case 'cal.removeBlock':
        _blocks.remove(params['id']) ?? (throw CalendarMockProblem('not_found'));
        return null;
      case 'cal.closures':
        return _closures;
    }
    throw StateError('Unknown cal mock handler: $name');
  }
}

/// An error answer: [file] names a file in `assets/mock/errors/`.
class CalendarMockProblem implements Exception {
  CalendarMockProblem(this.file);
  final String file;
}
