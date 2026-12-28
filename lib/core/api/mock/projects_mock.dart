import 'dart:math' as math;

/// The projects routes of the offline (mock) API: the leads board, one project, the edit / complete / lost / reopen
/// actions, filing an appointment under a project and a project's finance. The stage is derived from the project's
/// milestones and appointments the way the server does it (`deriveProjectStage`), never set by hand.
///
/// The seed is `assets/mock/projects/seed.json`: projects with their appointments, payments and reschedules, plus the
/// customers who never asked to book. State lives for the life of the app.
class ProjectsMock {
  ProjectsMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  final Map<String, _Project> _projects = {};
  List<Map<String, dynamic>> _leads = [];
  Future<void>? _loading;
  var _seq = 0;

  /// One load, which every call waits for: a request that arrives while the seed is still being read must not find the
  /// store half empty.
  Future<void> _load() => _loading ??= _read();

  Future<void> _read() async {
    final seed = await _fresh('projects/seed.json') as Map<String, dynamic>;
    for (final raw in (seed['projects'] as List).cast<Map<String, dynamic>>()) {
      final p = _Project(raw);
      _projects[p.id] = p;
    }
    _leads = (seed['leadsWithoutProject'] as List).cast<Map<String, dynamic>>();
  }

  Future<void> ensureLoaded() => _load();

  /// The project's appointments as the calendar mock needs them (it files them next to its own, under the real project).
  List<Map<String, dynamic>> calendarSeeds() {
    final out = <Map<String, dynamic>>[];
    for (final p in _projects.values) {
      final sessions = [for (final a in p.appointments) if (a.kind == 'session' && !a.notHappening) a];
      for (final a in p.appointments) {
        final deposit = p.payments.where((x) => x['appointmentId'] == a.id && x['kind'] == 'deposit' && x['status'] == 'verified').fold<int>(0, (t, x) => t + (x['amount'] as int));
        out.add({
          'id': a.id,
          'projectId': p.id,
          'customerId': p.customerId,
          'chatId': p.conversationId,
          'staffId': p.staffId,
          'start': a.start,
          'minutes': switch (a.kind) { 'consultation' => 30, 'touch_up' => 60, _ => 150 },
          'kind': a.kind,
          'status': a.status,
          'style': p.title,
          'priceMin': a.finalPrice == null && a.kind != 'consultation' ? p.quoteMin : null,
          'priceMax': a.finalPrice == null && a.kind != 'consultation' ? p.quoteMax : null,
          'finalPrice': a.finalPrice,
          'chargeWaived': a.chargeWaived,
          'deposit': deposit > 0 ? deposit : null,
          'hasDeposit': deposit > 0,
          'sessionNumber': sessions.contains(a) ? sessions.indexOf(a) + 1 : null,
          'sessionCount': sessions.length,
        });
      }
    }
    return out;
  }

  /// The calendar booked a new appointment under [projectId]. Returns where it falls among the project's sessions
  /// (null when the project is unknown to this mock, or the appointment is not a session).
  ({int number, int count})? addCalendarAppointment(String projectId, {required String id, required String kind, required String status, required DateTime start}) {
    final p = _projects[projectId];
    if (p == null) return null;
    p.appointments
      ..add(_Appointment({'id': id, 'kind': kind, 'status': status, 'startTime': start.toUtc().toIso8601String(), 'finalPrice': null, 'chargeWaived': false}))
      ..sort((a, b) => a.start.compareTo(b.start));
    p.touchStage();
    final sessions = [for (final a in p.appointments) if (a.kind == 'session' && !a.notHappening) a];
    final at = sessions.indexWhere((a) => a.id == id);
    return at == -1 ? null : (number: at + 1, count: sessions.length);
  }

  /// An appointment went to another artist with `moveProject`: its project follows. False when it was theirs already.
  bool assignArtist(String projectId, String staffId, String? staffName) {
    final p = _projects[projectId];
    if (p == null || p.staffId == staffId) return false;
    p.staffId = staffId;
    p.staffName = staffName;
    return true;
  }

  /// The calendar changed one of this mock's appointments (status, time, or closing it with a price and what was paid).
  void applyCalendarChange(String id, {String? status, DateTime? start, int? finalPrice, bool? chargeWaived, List<Map<String, dynamic>> payments = const []}) {
    for (final p in _projects.values) {
      for (final a in p.appointments) {
        if (a.id != id) continue;
        if (status != null) a.status = status;
        if (start != null) a.start = start;
        if (chargeWaived != null) a.chargeWaived = chargeWaived;
        if (finalPrice != null) a.finalPrice = finalPrice;
        for (final pay in payments) {
          p.payments.add({
            'id': 'pay-${p.id}-${p.payments.length + 1}',
            'appointmentId': id,
            'kind': 'payment',
            'method': pay['method'],
            'amount': pay['amount'],
            'status': 'verified',
            'receivedAt': DateTime.now().toUtc().toIso8601String(),
          });
        }
        p.touchStage();
        return;
      }
    }
  }

  /// Answers one of the projects routes (`projects.pipeline`, `projects.details`, ...). Throws [ProjectsMockProblem] for an error answer.
  Future<Object?> handle(String name, Map<String, dynamic> body, Map<String, String> params, {Map<String, String> staffNames = const {}}) async {
    await _load();
    switch (name) {
      case 'projects.moveArtist':
        final p = _get(params['id']);
        final to = body['staffId'] as String?;
        if (to == p.staffId) throw ProjectsMockProblem('artist_unchanged');
        p.staffId = to;
        p.staffName = staffNames[to];
        // The appointments that went along live in the calendar mock: the adapter fills the list in.
        return {'project': _details(p), 'movedAppointmentIds': <String>[], 'customerTold': body['notifyCustomer'] == false ? 'not_asked' : 'sent'};
      case 'projects.pipeline':
        final rows = _projects.values.toList()..sort((a, b) => b.stageChangedAt.compareTo(a.stageChangedAt));
        return {'projects': [for (final p in rows) _pipelineRow(p)], 'leadsWithoutProject': _leads};
      case 'projects.open':
        final customerId = params['q.customerId'];
        return [
          for (final p in _projects.values)
            if (p.customerId == customerId && !p.closed) {'id': p.id, 'title': p.title, 'stage': p.stage},
        ];
      case 'projects.details':
        return _details(_get(params['id']));
      case 'projects.finance':
        return _finance(_get(params['id']));
      case 'projects.update':
        final p = _get(params['id']);
        final min = body.containsKey('quoteMin') ? body['quoteMin'] as int? : p.quoteMin;
        final max = body.containsKey('quoteMax') ? body['quoteMax'] as int? : p.quoteMax;
        if (min != null && max != null && min > max) throw ProjectsMockProblem('quote_range_invalid');
        if (body['title'] is String) p.title = (body['title'] as String).trim();
        if (body.containsKey('quoteMin')) p.quoteMin = min;
        if (body.containsKey('quoteMax')) p.quoteMax = max;
        if (body.containsKey('estimatedSessions')) p.estimatedSessions = body['estimatedSessions'] as int?;
        return _details(p);
      case 'projects.estimate':
        final p = _get(params['id']);
        if (p.lostAt != null) throw ProjectsMockProblem('project_is_lost');
        if (p.appointments.any((a) => a.kind == 'session' && !a.notHappening)) throw ProjectsMockProblem('project_has_session');
        if (p.conversationId == null) throw ProjectsMockProblem('customer_has_no_conversation');
        p.quoteMin = body['priceMin'] as int?;
        p.quoteMax = body['priceMax'] as int?;
        p.estimatedSessions = body['sessions'] as int? ?? 1;
        p.quoteSent = true;
        p.touchStage();
        return null;
      case 'projects.lost':
        final p = _get(params['id']);
        if (p.lostAt != null) throw ProjectsMockProblem('project_already_lost');
        final now = DateTime.now().toUtc();
        // A future active appointment has to be cancelled first, as on the server.
        if (p.appointments.any((a) => (a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now))) {
          throw ProjectsMockProblem('project_has_active_appointments');
        }
        p.lostAt = now;
        p.lostReason = '${body['reason'] ?? 'other'}';
        final note = '${body['note'] ?? ''}'.trim();
        p.lostNote = note.isEmpty ? null : note;
        p.touchStage();
        return _details(p);
      case 'projects.reopen':
        final p = _get(params['id']);
        if (p.lostAt == null && p.completedAt == null) throw ProjectsMockProblem('project_already_open');
        p.lostAt = null;
        p.lostReason = null;
        p.lostNote = null;
        p.completedAt = null;
        p.touchStage();
        return _details(p);
      case 'projects.complete':
        final p = _get(params['id']);
        if (p.completedAt != null) throw ProjectsMockProblem('project_already_completed');
        if (p.lostAt != null) throw ProjectsMockProblem('project_is_lost');
        p.completedAt = DateTime.now().toUtc();
        p.touchStage();
        return _details(p);
      case 'projects.attach':
        final target = _get(params['id']);
        for (final other in _projects.values) {
          final i = other.appointments.indexWhere((a) => a.id == params['appointmentId']);
          if (i == -1) continue;
          if (other.customerId != target.customerId) throw ProjectsMockProblem('project_customer_mismatch');
          final moved = other.appointments.removeAt(i);
          target.appointments.add(moved);
          target.appointments.sort((a, b) => a.start.compareTo(b.start));
          other.touchStage();
          target.touchStage();
          return {'projectId': target.id};
        }
        throw ProjectsMockProblem('appointment_not_found');
      case 'projects.split':
        for (final other in _projects.values) {
          final i = other.appointments.indexWhere((a) => a.id == params['appointmentId']);
          if (i == -1) continue;
          final moved = other.appointments.removeAt(i);
          final created = _Project.empty('p-new-${++_seq}', from: other)..appointments.add(moved);
          created.touchStage();
          other.touchStage();
          _projects[created.id] = created;
          return {'projectId': created.id};
        }
        throw ProjectsMockProblem('appointment_not_found');
    }
    throw StateError('Unknown projects mock handler: $name');
  }

  _Project _get(String? id) => _projects[id] ?? (throw ProjectsMockProblem('project_not_found'));

  Map<String, dynamic> _pipelineRow(_Project p) {
    final now = DateTime.now().toUtc();
    final next = p.appointments.where((a) => (a.status == 'pending' || a.status == 'confirmed') && a.start.isAfter(now)).toList();
    final done = p.appointments.where((a) => a.kind == 'session' && a.status == 'completed').toList()..sort((a, b) => b.start.compareTo(a.start));
    final b = p.balance();
    // The oldest confirmed session or touch-up that has started and is not closed (the server's `awaitingClose`).
    final waiting = p.appointments.where((a) => a.status == 'confirmed' && a.kind != 'consultation' && !a.start.isAfter(now)).toList();
    final sessions = [for (final a in p.appointments) if (a.kind == 'session' && !a.notHappening) a];
    return {
      'projectId': p.id,
      'title': p.title,
      'stage': p.stage,
      'stageChangedAt': p.stageChangedAt,
      'customerId': p.customerId,
      'customerName': p.customerName,
      'customerPhone': p.customerPhone,
      'source': p.source,
      'conversationId': p.conversationId,
      'staffId': p.staffId,
      'staffName': p.staffName,
      'quoteMin': p.quoteMin,
      'quoteMax': p.quoteMax,
      'nextAppointmentAt': next.isEmpty ? null : next.first.start.toIso8601String(),
      'awaitingClose': waiting.isEmpty
          ? null
          : {
              'appointmentId': waiting.first.id,
              'kind': waiting.first.kind,
              'startTime': waiting.first.start.toIso8601String(),
              'sessionNumber': sessions.contains(waiting.first) ? sessions.indexOf(waiting.first) + 1 : null,
            },
      'sessionsDone': done.length,
      'estimatedSessions': p.estimatedSessions,
      'lastSessionAt': done.isEmpty ? null : done.first.start.toIso8601String(),
      'lostReason': p.lostReason,
      'lostNote': p.lostNote,
      'due': b.due,
      'credit': b.credit,
    };
  }

  Map<String, dynamic> _details(_Project p) {
    final sessions = [for (final a in p.appointments) if (a.kind == 'session' && !a.notHappening) a];
    final hasConsultation = p.appointments.any((a) => a.kind == 'consultation' && !a.notHappening);
    final siblings = [for (final o in _projects.values) if (o.customerId == p.customerId && o.id != p.id) o];
    final attachable = <Map<String, dynamic>>[
      for (final o in siblings)
        for (final a in o.appointments) {'id': a.id, 'kind': a.kind, 'status': a.status, 'startTime': a.start.toIso8601String(), 'projectTitle': o.title},
    ]..sort((a, b) => (b['startTime'] as String).compareTo(a['startTime'] as String));
    return {
      'id': p.id,
      'title': p.title,
      'stage': p.stage,
      'stageChangedAt': p.stageChangedAt,
      'lostReason': p.lostReason,
      'lostNote': p.lostNote,
      'quoteMin': p.quoteMin,
      'quoteMax': p.quoteMax,
      'estimatedSessions': p.estimatedSessions,
      'customer': {'id': p.customerId, 'name': p.customerName, 'phone': p.customerPhone},
      'canManage': true,
      'timeline': [
        for (final a in p.appointments)
          {
            'id': a.id,
            'kind': a.kind,
            'status': a.status,
            'startTime': a.start.toIso8601String(),
            'projectPosition': {
              'sessionNumber': sessions.contains(a) ? sessions.indexOf(a) + 1 : null,
              'sessionCount': sessions.length,
              'hasConsultation': hasConsultation,
              'appointmentCount': p.appointments.length,
            },
          },
      ],
      'otherProjects': [for (final o in siblings) {'id': o.id, 'title': o.title, 'stage': o.stage}],
      'attachable': attachable,
      'primaryStaffId': p.staffId,
      'reschedules': p.reschedules,
      'files': p.files,
    };
  }

  Map<String, dynamic> _finance(_Project p) {
    final b = p.balance();
    return {
      'projectId': p.id,
      'title': p.title,
      'appointments': [
        for (final a in p.appointments)
          {'id': a.id, 'kind': a.kind, 'status': a.status, 'startTime': a.start.toIso8601String(), 'finalPrice': a.finalPrice, 'chargeWaived': a.chargeWaived},
      ],
      'payments': p.payments,
      'balance': {'billed': b.billed, 'paid': b.paid, 'refunded': b.refunded, 'due': b.due, 'credit': b.credit},
      'quoteMin': p.quoteMin,
      'quoteMax': p.quoteMax,
      'estimatedSessions': p.estimatedSessions,
      'depositApplication': 'first_session',
    };
  }
}

class _Appointment {
  _Appointment(Map<String, dynamic> j)
    : id = j['id'] as String,
      kind = j['kind'] as String,
      status = j['status'] as String,
      start = DateTime.parse(j['startTime'] as String),
      finalPrice = j['finalPrice'] as int?,
      chargeWaived = j['chargeWaived'] == true;

  final String id;
  final String kind;
  String status;
  DateTime start;
  int? finalPrice;
  bool chargeWaived;

  /// Cancelled and no-show appointments stay in the project but are not sessions.
  bool get notHappening => status == 'cancelled' || status == 'no_show';
}

class _Balance {
  const _Balance(this.billed, this.paid, this.refunded);
  final int billed;
  final int paid;
  final int refunded;
  int get due => math.max(billed - (paid - refunded), 0);
  int get credit => math.max((paid - refunded) - billed, 0);
}

class _Project {
  _Project(Map<String, dynamic> j)
    : id = j['id'] as String,
      customerId = j['customerId'] as String,
      customerName = j['customerName'] as String?,
      customerPhone = j['customerPhone'] as String,
      source = j['source'] as String?,
      conversationId = j['conversationId'] as String?,
      staffId = j['staffId'] as String?,
      staffName = j['staffName'] as String?,
      title = j['title'] as String,
      quoteMin = j['quoteMin'] as int?,
      quoteMax = j['quoteMax'] as int?,
      estimatedSessions = j['estimatedSessions'] as int?,
      quoteSent = j['quoteSent'] == true,
      lostAt = j['lostAt'] == null ? null : DateTime.parse(j['lostAt'] as String),
      lostReason = j['lostReason'] as String?,
      lostNote = j['lostNote'] as String?,
      completedAt = j['completedAt'] == null ? null : DateTime.parse(j['completedAt'] as String),
      stageChangedAt = j['stageChangedAt'] as String,
      appointments = [for (final a in (j['appointments'] as List).cast<Map<String, dynamic>>()) _Appointment(a)] {
    appointments.sort((a, b) => a.start.compareTo(b.start));
    var n = 0;
    final raw = (j['appointments'] as List).cast<Map<String, dynamic>>();
    for (final pay in (j['payments'] as List).cast<Map<String, dynamic>>()) {
      final index = pay['appointmentIndex'] as int?;
      payments.add({
        'id': 'pay-$id-${++n}',
        'appointmentId': index == null || index >= raw.length ? null : raw[index]['id'],
        'kind': pay['kind'],
        'method': pay['method'],
        'amount': pay['amount'],
        'status': pay['status'],
        'receivedAt': pay['receivedAt'],
      });
    }
    for (final r in (j['reschedules'] as List).cast<Map<String, dynamic>>()) {
      final index = r['appointmentIndex'] as int;
      reschedules.add({
        'appointmentId': raw[index]['id'],
        'fromStart': r['fromStart'],
        'toStart': r['toStart'],
        'actor': r['actor'],
        'at': r['at'],
      });
    }
    final f = (j['files'] as Map?)?.cast<String, dynamic>();
    files = {'inspiration': f?['inspiration'] ?? const [], 'receipts': f?['receipts'] ?? const []};
    stage = _derive();
  }

  /// A new, empty project for the same customer as [from] (what splitting an appointment out creates).
  _Project.empty(this.id, {required _Project from})
    : customerId = from.customerId,
      customerName = from.customerName,
      customerPhone = from.customerPhone,
      source = from.source,
      conversationId = from.conversationId,
      staffId = from.staffId,
      staffName = from.staffName,
      title = 'פרויקט חדש',
      quoteSent = false,
      appointments = [],
      stageChangedAt = DateTime.now().toUtc().toIso8601String() {
    files = {'inspiration': const [], 'receipts': const []};
    stage = _derive();
  }

  final String id;
  final String customerId;
  final String? customerName;
  final String customerPhone;
  final String? source;
  final String? conversationId;
  String? staffId;
  String? staffName;
  String title;
  int? quoteMin;
  int? quoteMax;
  int? estimatedSessions;
  bool quoteSent;
  DateTime? lostAt;
  String? lostReason;
  String? lostNote;
  DateTime? completedAt;
  String stageChangedAt;
  late String stage;
  final List<_Appointment> appointments;
  final List<Map<String, dynamic>> payments = [];
  final List<Map<String, dynamic>> reschedules = [];

  /// The customer's inspiration pictures and receipts (BC-072), as the server sends them.
  late final Map<String, dynamic> files;

  bool get closed => lostAt != null || completedAt != null;

  _Balance balance() {
    var billed = 0, paid = 0, refunded = 0;
    for (final a in appointments) {
      if (a.status == 'completed' && !a.chargeWaived) billed += a.finalPrice ?? 0;
    }
    for (final p in payments) {
      if (p['status'] != 'verified') continue;
      if (p['kind'] == 'refund') {
        refunded += p['amount'] as int;
      } else {
        paid += p['amount'] as int;
      }
    }
    return _Balance(billed, paid, refunded);
  }

  /// Recomputes the stage after the project's milestones or appointments changed.
  void touchStage() {
    final next = _derive();
    if (next != stage) {
      stage = next;
      stageChangedAt = DateTime.now().toUtc().toIso8601String();
    }
  }

  bool _has(String kind, List<String> statuses) => appointments.any((a) => a.kind == kind && statuses.contains(a.status));

  /// The server's `deriveProjectStage`: the first rule that matches wins.
  String _derive() {
    if (lostAt != null) return 'lost';
    if (completedAt != null) return 'completed';
    if (_has('session', ['completed'])) return 'in_progress';
    if (_has('session', ['confirmed'])) return 'booked';
    if (quoteSent) return 'quoted';
    if (_has('consultation', ['completed'])) return 'consultation_done';
    if (_has('consultation', ['pending', 'confirmed'])) return 'consultation_scheduled';
    return 'inquiry';
  }
}

/// An error answer: [file] names `assets/mock/errors/<file>.json`.
class ProjectsMockProblem implements Exception {
  ProjectsMockProblem(this.file);
  final String file;
}
