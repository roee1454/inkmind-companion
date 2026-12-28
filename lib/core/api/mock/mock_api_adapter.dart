import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'access_tokens_mock.dart';
import 'calendar_mock.dart';
import 'analytics_mock.dart';
import 'costs_mock.dart';
import 'customers_mock.dart';
import 'notifications_mock.dart';
import 'past_chats_mock.dart';
import 'projects_mock.dart';
import 'mock_presets.dart';
import 'setup_mock.dart';
import 'waitlist_mock.dart';
import 'wordings_mock.dart';

/// Offline mode: answers the app's HTTP calls from JSON files in `assets/mock/` instead of reaching the server.
///
/// It plugs in as Dio's [HttpClientAdapter], so the generated client, the auth interceptor and every repository run
/// unchanged. The responses are plain files grouped by app area (`assets/mock/<category>/…`, see its README); a
/// route that depends on state (sign in, edits) names a Dart handler below that fills the file in. State lives for the
/// life of the app. Turn it on with `--dart-define=MOCK_API=true`. Demo sign-in: the Google button (the mock signs in as the preset's owner or default role).
///
/// Which data it starts with is a [MockPreset] (`assets/mock/presets/`, see its README): the preset can replace or patch
/// any seed file, generate a whole studio, start the server without an owner, or make requests fail.
class MockApiAdapter implements HttpClientAdapter {
  MockApiAdapter({this.latency, AssetBundle? bundle, this.needsBootstrap = false, this.presetId = MockPreset.defaultId})
    : _bundle = bundle ?? rootBundle;

  static const _root = 'assets/mock';

  /// How long each answer takes; null uses the preset's own (250 ms unless it says otherwise).
  final Duration? latency;
  final AssetBundle _bundle;
  final String presetId;
  bool needsBootstrap;

  /// The preset in use; available once the first request was answered (or after [ready]).
  late MockPreset preset;

  Future<void>? _loading;
  final List<_Route> _routes = [];
  final Map<String, Object?> _files = {};
  var _seq = 0;
  var _cookieSession = false;
  late Map<String, dynamic> _studio;
  final Map<String, Map<String, dynamic>> _staff = {};
  final Map<String, String> _invites = {};
  final Set<String> _calendar = {};
  final List<Map<String, dynamic>> _passkeys = [];
  String? _ownerId;
  final Map<String, Map<String, dynamic>> _chats = {};
  final Map<String, List<Map<String, dynamic>>> _messages = {};
  Future<void>? _chatsLoad;

  /// The parked questions (BC-087), loaded with the conversations.
  final List<Map<String, dynamic>> _parked = [];
  late final _customersMock = CustomersMock(_fresh);
  late final _calendarMock = CalendarMock(_fresh, _projectsMock);
  late final _waitlistMock = WaitlistMock(_fresh, (id) async {
    final staff = {for (final s in _staff.values) s['id'] as String: s['name'] as String};
    try {
      return ((await _calendarMock.handle('cal.get', null, const {}, {'id': id}, staff)) as Map<String, dynamic>)['startTime'] as String?;
    } on CalendarMockProblem {
      return null;
    }
  });
  late final _projectsMock = ProjectsMock(_fresh);
  late final _notificationsMock = NotificationsMock(_fresh);
  late final _pastMock = PastChatsMock(_fresh);
  late final _costsMock = CostsMock(_fresh);
  late final _tokensMock = AccessTokensMock(_fresh);
  late final _wordingsMock = WordingsMock(_fresh);
  late final _analyticsMock = AnalyticsMock(_fresh);
  late final _setupMock = SetupMock(preset.setup);

  /// Completes when the preset and the seed data are loaded. Tests call it to read [preset] before the first request.
  Future<void> ready() => _load();

  Future<void> _load() => _loading ??= () async {
    preset = await MockPreset.load(_bundle, presetId);
    needsBootstrap = needsBootstrap || preset.needsBootstrap;
    final manifest = jsonDecode(await _bundle.loadString('$_root/manifest.json')) as Map<String, dynamic>;
    for (final category in (manifest['categories'] as List).cast<String>()) {
      final routes = jsonDecode(await _bundle.loadString('$_root/$category/routes.json')) as List;
      for (final r in routes.cast<Map<String, dynamic>>()) {
        final file = r['file'] as String?;
        _routes.add(_Route(
          method: r['method'] as String,
          pattern: RegExp('^${RegExp.escape(r['path'] as String).replaceAllMapped(RegExp(r'\\\{(\w+)\\\}'), (m) => '(?<${m[1]}>[^/]+)')}\$'),
          status: (r['status'] as int?) ?? 200,
          category: category,
          file: file,
          handler: r['handler'] as String?,
        ));
      }
    }
    _studio = Map<String, dynamic>.from(await _file('settings/studio.json') as Map);
    if (!needsBootstrap) {
      final owner = Map<String, dynamic>.from(await _file('staff/owner.json') as Map);
      _staff[owner['id'] as String] = owner;
      _ownerId = owner['id'] as String;
      for (final m in (await _file('staff/team.json') as List).cast<Map<String, dynamic>>()) {
        _staff[m['id'] as String] = Map<String, dynamic>.from(m);
      }
      for (final c in (await _file('google_calendar/connected.json') as List).cast<Map<String, dynamic>>()) {
        _calendar.add(c['staffId'] as String);
      }
    }
  }();

  /// A seed file as the active preset sees it: its own copy, else the base file with the preset's patch on top.
  Future<Object?> _file(String relative) async {
    final cached = _files[relative];
    if (cached != null) return cached;
    var value = preset.fileFor(relative) ?? jsonDecode(await _bundle.loadString('$_root/$relative'));
    final patch = preset.patchFor(relative);
    if (patch != null && value is Map) value = {...value, ...patch};
    return _files[relative] = value;
  }

  Future<Map<String, dynamic>> _error(String name, [Map<String, String> vars = const {}]) async {
    var text = jsonEncode(await _file('errors/$name.json'));
    vars.forEach((k, v) => text = text.replaceAll('{$k}', v));
    return jsonDecode(text) as Map<String, dynamic>;
  }

  Map<String, dynamic>? get _owner => _ownerId == null ? null : _staff[_ownerId];

  /// Who the mock signs in: the preset's default role when it names one, else the owner.
  Map<String, dynamic>? get _member =>
      (preset.defaultRole == null ? null : _staff.values.where((e) => e['role'] == preset.defaultRole && e['active'] == true).firstOrNull) ?? _owner;

  /// The setup steps that depend on the team, as the server works them out for the signed-in owner.
  Future<Map<String, bool>> _setupFacts() async {
    await _pastMock.load();
    final working = _staff.values.where((s) => s['active'] == true && s['invitePending'] != true).toList();
    final me = _owner;
    return {
      'work_hours': working.isNotEmpty && working.every((s) => ((s['workHours'] as List?) ?? const []).isNotEmpty),
      'google_calendar': _ownerId != null && _calendar.contains(_ownerId),
      'portfolio': ((me?['portfolioUrl'] as String?) ?? '').trim().isNotEmpty,
      'team': _staff.values.where((s) => s['active'] == true).length > 1,
      'past_chats': _pastMock.any,
    };
  }

  Map<String, dynamic> _staffSummary(Map<String, dynamic> s) => {
    'id': s['id'],
    'name': s['name'],
    'email': s['email'],
    'phone': s['phone'],
    'role': s['role'],
    'isAdmin': s['role'] != 'staff',
  };

  Future<Map<String, dynamic>> _session(Map<String, dynamic> s) async {
    final base = Map<String, dynamic>.from(await _file('auth/session.json') as Map);
    final n = ++_seq;
    return {...base, 'accessToken': '${base['accessToken']}-$n', 'refreshToken': '${base['refreshToken']}-$n', 'staff': _staffSummary(s)};
  }

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    await _load();
    await Future<void>.delayed(latency ?? preset.latency);
    final path = options.path.startsWith('http') ? Uri.parse(options.path).path : options.path;
    final method = options.method.toUpperCase();
    final fault = preset.faultFor(method, path);
    if (fault != null) {
      if (fault.isConnection) {
        throw DioException.connectionError(requestOptions: options, reason: 'Mock preset "${preset.id}": no connection');
      }
      return _problem(fault.problem);
    }
    final raw = options.data is String && (options.data as String).isNotEmpty ? jsonDecode(options.data as String) : options.data;
    final body = raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
    // An upload: its text fields as the body, and the file as a `data:` link so the preview can draw a picture.
    if (raw is FormData) {
      for (final f in raw.fields) {
        body[f.key] = f.value;
      }
      for (final f in raw.files) {
        // Dio has already read the file to send it; a clone reads the bytes again.
        final bytes = <int>[for (final chunk in await f.value.clone().finalize().toList()) ...chunk];
        final mime = f.value.contentType?.mimeType ?? 'application/octet-stream';
        body['_file'] = {'mime': mime, 'bytes': bytes.length, 'url': 'data:$mime;base64,${base64Encode(bytes)}'};
      }
    }
    try {
      for (final r in _routes) {
        if (r.method != method) continue;
        final match = r.pattern.firstMatch(path);
        if (match == null) continue;
        final params = {
          for (final n in match.groupNames) n: match.namedGroup(n)!,
          for (final e in options.queryParameters.entries) 'q.${e.key}': '${e.value}',
        };
        return await _respond(r, body, params);
      }
      return _problem(await _error('not_implemented', {'method': method, 'path': path}));
    } on _Problem catch (p) {
      final body = await _error(p.file);
      return _problem(p.detail == null ? body : {...body, 'detail': p.detail});
    }
  }

  Future<ResponseBody> _respond(_Route r, Map<String, dynamic> b, Map<String, String> params) async {
    final template = r.file == null ? null : await _file('${r.category}/${r.file}');
    final out = r.handler == null ? template : await _handle(r.handler!, template, b, params);
    return out == null ? ResponseBody.fromString('', r.status) : _json(r.status, out);
  }

  Future<Object?> _handle(String name, Object? template, Map<String, dynamic> b, Map<String, String> params) async {
    if (name == 'cards.list') {
      // The server puts the customer's blacklist mark on every decision card.
      final cards = (template as Map<String, dynamic>)['cards'] as List;
      return {
        'cards': [for (final c in cards.cast<Map<String, dynamic>>()) {...c, 'customerBlacklist': await _customersMock.markOf(c['customerId'])}],
      };
    }
    if (name.startsWith('waitlist.')) {
      try {
        return await _waitlistMock.handle(name, params);
      } on WaitlistMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('customers.')) {
      try {
        return await _customersMock.handle(name, b, params);
      } on CustomersMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('cal.')) {
      try {
        return await _calendarMock.handle(name, template, b, params, {for (final s in _staff.values) s['id'] as String: s['name'] as String});
      } on CalendarMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('projects.')) {
      final staffNames = {for (final s in _staff.values) s['id'] as String: s['name'] as String};
      // A project that changes hands takes its open appointments along, and those live in the calendar mock: it is asked
      // first (all of them or none), then the project moves, then they follow.
      final moving = name == 'projects.moveArtist';
      final withAppointments = moving && b['moveAppointments'] != false;
      try {
        // The calendar files a project's appointments under the project's artist when it first loads: that has to be
        // the artist they had before the move.
        if (moving) await _calendarMock.ensureLoaded(staffNames);
        if (withAppointments && b['allowException'] != true) _calendarMock.checkProjectMove(params['id']!, b['staffId'] as String);
        final out = await _projectsMock.handle(name, b, params, staffNames: staffNames);
        if (withAppointments && out is Map<String, dynamic>) {
          out['movedAppointmentIds'] = _calendarMock.moveProjectTo(params['id']!, b['staffId'] as String, asException: b['allowException'] == true);
        }
        return out;
      } on ProjectsMockProblem catch (p) {
        throw _Problem(p.file);
      } on CalendarMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('notifications.')) {
      try {
        return await _notificationsMock.handle(name, b, params);
      } on NotificationsMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('costs.')) {
      try {
        return await _costsMock.handle(name, b, params);
      } on CostsMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('tokens.')) {
      try {
        return await _tokensMock.handle(name, b, params);
      } on AccessTokensMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('past.')) {
      try {
        await _loadChats();
        return _pastMock.handle(name, b, params, join: _joinPast);
      } on PastChatsMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('analytics.')) return _analyticsMock.handle(name, params);
    if (name.startsWith('setup.')) {
      try {
        return _setupMock.handle(name, b, params, template, await _setupFacts());
      } on SetupMockProblem catch (p) {
        throw _Problem(p.file);
      }
    }
    if (name.startsWith('wordings.')) {
      try {
        return await _wordingsMock.handle(name, b, params, configured: _setupMock.whatsappConfigured, member: _member);
      } on WordingsMockProblem catch (p) {
        throw _Problem(p.file, p.detail);
      }
    }
    final chatId = params['id'];
    if (name.startsWith('chats.') && chatId != null) {
      await _loadChats();
      await _chatMessages(chatId);
    }
    switch (name) {
      case 'auth.bootstrapStatus':
        return {'needsBootstrap': needsBootstrap};
      case 'auth.googleStart':
        return {'url': 'https://accounts.google.com/o/oauth2/v2/auth?mock=1'};
      case 'auth.googleExchange':
        // A fresh studio makes the Google account its owner, with no name or phone yet, as the server does.
        if (needsBootstrap) {
          final owner = Map<String, dynamic>.from(await _file('staff/owner.json') as Map)
            ..['id'] = 'mock-staff-${++_seq}'
            ..['name'] = ''
            ..['phone'] = null;
          _staff[owner['id'] as String] = owner;
          _ownerId = owner['id'] as String;
          needsBootstrap = false;
          _cookieSession = true;
          return _session(owner);
        }
        final member = _member;
        if (member == null) throw _Problem('google_handoff_invalid');
        _cookieSession = true;
        return _session(member);
      case 'auth.passkeyRegisterOptions':
        return {'options': {'challenge': 'mock'}};
      case 'auth.passkeyRegister':
        final passkey = {
          'id': 'mock-passkey-${++_seq}',
          'deviceName': b['deviceName'],
          'backedUp': true,
          'createdAt': DateTime.now().toUtc().toIso8601String(),
          'lastUsedAt': null,
        };
        _passkeys.add(passkey);
        return passkey;
      case 'auth.passkeyLoginOptions':
        return {'challengeId': 'mock-challenge', 'options': {'challenge': 'mock'}};
      case 'auth.passkeyLogin':
        final owner = _owner;
        if (owner == null || _passkeys.isEmpty) throw _Problem('invalid_code');
        _cookieSession = true;
        return _session(owner);
      case 'auth.passkeys':
        return {'items': _passkeys};
      case 'auth.passkeyRevoke':
        _passkeys.removeWhere((p) => p['id'] == params['id']);
        return null;
      case 'auth.refresh':
        final owner = _owner;
        if (owner == null || !(b['refreshToken'] != null || _cookieSession)) throw _Problem('invalid_token');
        return _session(owner);
      case 'auth.me':
        final owner = _owner;
        if (owner == null) throw _Problem('unauthorized');
        return _staffSummary(owner);
      case 'auth.inviteVerify':
        final s = _staff[_invites[b['token']]];
        if (s == null) return _file('auth/invite_not_found.json');
        if (s['invitePending'] != true) return _file('auth/invite_already_accepted.json');
        final valid = Map<String, dynamic>.from(await _file('auth/invite_valid.json') as Map);
        return {...valid, 'staff': {'name': s['name'], 'email': s['email'], 'role': s['role']}};
      case 'auth.inviteAccept':
        final s = _staff[_invites[b['token']]];
        if (s == null) throw _Problem('invite_not_found');
        s['invitePending'] = false;
        s['phone'] = b['phone'];
        _cookieSession = true;
        return _session(s);
      case 'onboarding.gaps':
        final gaps = template! as Map<String, dynamic>;
        final s = _owner;
        return [
          if (((s?['name'] as String?) ?? '').trim().isEmpty) gaps['name'],
          if ((s?['phone'] ?? '') == '') gaps['phone'],
          if ((s?['portfolioUrl'] ?? '') == '') gaps['portfolio'],
          if (((s?['workHours'] as List?) ?? const []).isEmpty) gaps['hours'],
        ];
      case 'onboarding.complete':
        _studio['onboardingCompleted'] = true;
        return null;
      case 'settings.studio':
        return _studio;
      case 'settings.customerBot':
        // A saved setting stays saved for the session, so a page shows what was just saved on it.
        final bot = template! as Map;
        for (final e in b.entries) {
          bot[e.key] = switch (e.key) {
            'botTexts' => {...bot['botTexts'] as Map, ...e.value as Map},
            'botContext' => (e.value as String).trim(),
            _ => e.value,
          };
        }
        return bot;
      case 'staff.create':
        if (_staff.values.any((e) => e['email'] == (b['email'] as String).toLowerCase())) throw _Problem('email_taken');
        final token = 'mock-invite-${++_seq}';
        final base = Map<String, dynamic>.from(await _file('staff/new_member.json') as Map);
        final s = {
          ...base,
          'id': 'mock-invited-${++_seq}',
          'name': b['name'],
          'email': (b['email'] as String).toLowerCase(),
          'role': b['role'] ?? 'staff',
        };
        _staff[s['id'] as String] = s;
        _invites[token] = s['id'] as String;
        final result = jsonDecode(jsonEncode(template).replaceAll('{token}', token)) as Map<String, dynamic>;
        return {...result, 'staff': s};
      case 'staff.list':
        return _staff.values.toList();
      case 'staff.get':
      case 'staff.update':
        final s = _staff[params['id']] ?? (throw _Problem('not_found'));
        if (name == 'staff.update') {
          final leavesOwnership = s['role'] == 'owner' && s['active'] == true && ((b['role'] ?? s['role']) != 'owner' || (b['active'] ?? true) == false);
          if (leavesOwnership && !_staff.values.any((o) => o['id'] != s['id'] && o['role'] == 'owner' && o['active'] == true)) throw _Problem('last_owner');
          for (final k in ['name', 'phone', 'portfolioUrl', 'bio', 'workHours', 'role', 'active', 'notificationsEnabled', 'notificationLevel']) {
            if (b.containsKey(k)) s[k] = b[k];
          }
        }
        return s;
      case 'staff.remove':
        final gone = _staff[params['id']] ?? (throw _Problem('not_found'));
        if (gone['role'] == 'owner' && gone['active'] == true && !_staff.values.any((o) => o['id'] != gone['id'] && o['role'] == 'owner' && o['active'] == true)) throw _Problem('last_owner');
        _staff.remove(gone['id']);
        return null;
      case 'staff.resendInvite':
        final pending = _staff[params['id']] ?? (throw _Problem('not_found'));
        if (pending['invitePending'] != true) throw _Problem('invite_not_pending');
        final fresh = 'mock-invite-${++_seq}';
        _invites[fresh] = pending['id'] as String;
        return jsonDecode(jsonEncode(template).replaceAll('{token}', fresh));
      case 'calendar.connections':
        return [
          for (final id in _calendar)
            {
              'staffId': id,
              'staffName': _staff[id]?['name'],
              'email': _staff[id]?['email'],
              'picture': null,
              'connectedAt': DateTime.now().toUtc().toIso8601String(),
            },
        ];
      case 'calendar.connect':
        if (!_setupMock.googleConfigured) throw _Problem('google_not_configured');
        // No Google here: approval is instant, so the next status check reports connected.
        _calendar.add(params['staffId']!);
        return template;
      case 'calendar.disconnect':
        _calendar.remove(params['staffId']);
        return null;

      // ── conversations ──
      case 'chats.list':
        await _loadChats();
        // The inbox row carries the customer's mark as it is now, also one set a moment ago.
        for (final c in _chats.values) {
          c['customerBlacklisted'] = await _customersMock.markOf(c['customerId']) != null;
        }
        return _chats.values.toList();

      // ── parked questions ──
      case 'parked.list':
        await _loadChats();
        final all = params['q.state'] == 'all';
        final conversation = params['q.conversationId'];
        return {
          'questions': [
            for (final q in _parked)
              if ((all || _parkedWaiting(q)) && (conversation == null || q['conversationId'] == conversation)) q,
          ],
        };
      case 'parked.answer':
        await _loadChats();
        final q = _parkedById(params['qid']!);
        final chatId = q['conversationId'] as String;
        await _chatMessages(chatId);
        final clientId = b['clientId'] as String?;
        final already = (_messages[chatId] ?? const []).where((m) => clientId != null && m['clientId'] == clientId).firstOrNull;
        if (already != null) return already;
        if (!_parkedWaiting(q)) throw _Problem('parked_question_not_open');
        final window = DateTime.tryParse('${_chats[chatId]?['windowExpiresAt']}');
        if (window == null || window.isBefore(DateTime.now())) throw _Problem('whatsapp_window_closed');
        final text = '${b['text'] ?? ''}'.trim();
        if (text.isEmpty) throw _Problem('not_found');
        final m = _appendStaff(chatId, text, clientId: clientId)..['answersParkedQuestion'] = q['id'];
        q['state'] = 'answered';
        q['answer'] = {'text': text, 'at': m['timestamp'], 'byName': m['senderStaffName']};
        _countParked();
        return m;
      case 'parked.resolve':
        await _loadChats();
        final q = _parkedById(params['qid']!);
        if (!_parkedWaiting(q)) throw _Problem('parked_question_not_open');
        q['state'] = 'resolved';
        _countParked();
        return null;
      case 'chats.marks':
        await _loadChats();
        final c = _chats[params['id']] ?? (throw _Problem('not_found'));
        final me = _member?['id'] as String?;
        List<String> own(String key, bool on) => [...(c[key] as List).cast<String>().where((s) => s != me), if (on && me != null) me];
        if (b['pinned'] == true) {
          final others = _chats.values.where((o) => o['id'] != c['id'] && o['archivedAt'] == null && (o['pinnedBy'] as List).contains(me));
          if (others.length >= 3) throw _Problem('pin_limit_reached');
        }
        if (b['unread'] == true) c['markedUnread'] = true;
        if (b['archived'] case final bool on) c['archivedAt'] = on ? DateTime.now().toUtc().toIso8601String() : null;
        if (b['pinned'] case final bool on) c['pinnedBy'] = own('pinnedBy', on);
        if (b['muted'] case final bool on) c['mutedBy'] = own('mutedBy', on);
        return c;
      case 'chats.react':
        await _loadChats();
        for (final e in _messages.entries) {
          final m = e.value.where((m) => m['id'] == params['messageId']).firstOrNull;
          if (m == null) continue;
          final window = DateTime.tryParse('${_chats[e.key]?['windowExpiresAt']}');
          if (window == null || window.isBefore(DateTime.now())) throw _Problem('whatsapp_window_closed');
          return m..['studioReaction'] = b['emoji'];
        }
        throw _Problem('not_found');
      case 'chats.unseenCount':
        await _loadChats();
        return {'count': _chats.values.fold<int>(0, (n, c) => n + (c['unreadCount'] as int))};
      case 'chats.messages':
        await _loadChats();
        final all = await _chatMessages(params['id']!);
        // Like the server: `before` is the id of a message of this conversation.
        final before = params['q.before'];
        final end = before == null ? all.length : all.indexWhere((m) => m['id'] == before);
        if (end < 0) throw _Problem('invalid_cursor');
        final limit = int.tryParse(params['q.limit'] ?? '') ?? 50;
        final older = all.sublist(0, end);
        final page = older.length > limit ? older.sublist(older.length - limit) : older;
        return {'messages': page.reversed.toList(), 'hasMore': older.length > limit};
      case 'chats.send':
      case 'chats.template':
        await _loadChats();
        final body = name == 'chats.template' ? (b['renderedBody'] ?? '') : (b['body'] ?? '');
        final clientId = b['clientId'] as String?;
        final sent = (_messages[params['id']] ?? const []).where((m) => clientId != null && m['clientId'] == clientId).firstOrNull;
        if (sent != null) return sent;
        return _appendStaff(params['id']!, '$body', template: name == 'chats.template', clientId: clientId)..addAll(_answers(params['id']!, b));
      case 'chats.attach':
        await _loadChats();
        final clientId = b['clientId'] as String?;
        final already = (_messages[params['id']] ?? const []).where((m) => clientId != null && m['clientId'] == clientId).firstOrNull;
        if (already != null) return already;
        final file = (b['_file'] as Map?) ?? const {};
        final mime = '${file['mime'] ?? 'application/octet-stream'}';
        final picture = mime == 'image/jpeg' || mime == 'image/png';
        return _appendMessage(params['id']!, 'staff', '${b['caption'] ?? ''}', type: picture ? 'image' : 'document', clientId: clientId)
          ..addAll({
            'mediaUrl': file['url'],
            'mediaDownloadUrl': file['url'],
            'mediaMime': mime,
            'mediaName': b['filename'],
            'mediaBytes': file['bytes'],
            ..._answers(params['id']!, b),
          });
      case 'chats.voice':
        await _loadChats();
        final clientId = b['clientId'] as String?;
        final already = (_messages[params['id']] ?? const []).where((m) => clientId != null && m['clientId'] == clientId).firstOrNull;
        if (already != null) return already;
        // Like the server: a request without its file is refused.
        final file = (b['_file'] as Map?) ?? (throw _Problem('file_required'));
        final m = _appendMessage(params['id']!, 'staff', '', type: 'audio', clientId: clientId)
          ..addAll({
            'mediaUrl': file['url'],
            'mediaMime': file['mime'],
            'audio': {'durationMs': 3000, 'waveform': List.filled(40, 50)},
            ..._answers(params['id']!, b),
          });
        _chats[params['id']]?['lastMessagePreview'] = 'הודעה קולית';
        return m;
      case 'chats.seen':
        await _loadChats();
        final c = _chats[params['id']] ?? (throw _Problem('not_found'));
        final n = c['unreadCount'] as int;
        c['unreadCount'] = 0;
        c['markedUnread'] = false;
        return {'readNotifications': n};
      case 'chats.takeOver':
        await _loadChats();
        _setChat(params['id']!, status: 'staff_handling', reason: null, control: 'staff');
        return template;
      case 'chats.resume':
        await _loadChats();
        _setChat(params['id']!, status: 'bot_active', reason: null, control: 'bot');
        if (b['triggerTurn'] == true) {
          _appendMessage(params['id']!, 'ai_bot', 'מעולה, אני ממשיך מכאן. אפשר לכתוב לי כל דבר.');
        }
        return template;
      case 'chats.pause':
        await _loadChats();
        _setChat(params['id']!, control: 'paused', pausedUntil: '${b['until']}');
        return template;
      case 'chats.language':
        await _loadChats();
        _chats[params['id']!]?['language'] = b['language'];
        return {'language': b['language']};
      case 'chats.block':
        await _loadChats();
        _setChat(params['id']!, control: 'blocked');
        return template;
      case 'chats.unblock':
        await _loadChats();
        _setChat(params['id']!, status: 'bot_active', reason: null, control: 'bot');
        return template;
      case 'chats.cancelTurn':
      case 'chats.mediaCategory':
        await _loadChats();
        return template;
      case 'chats.startWithTemplate':
        await _loadChats();
        final existing = _chats.values.where((c) => c['customerId'] == b['customerId']).firstOrNull;
        final id = existing?['id'] as String? ?? 'c${100 + ++_seq}';
        if (existing == null) {
          _chats[id] = {
            'id': id,
            'customerId': b['customerId'] ?? 'cust-new-$_seq',
            'customerName': b['customerName'] ?? 'לקוח חדש',
            'customerPhone': b['phone'] ?? '',
            'customerSource': 'whatsapp',
            'customerBlacklisted': false,
            'status': 'staff_handling',
            'staffCallReason': null,
            'staffCallDetails': null,
            'control': 'staff',
            'pausedUntil': null,
            'draftWaiting': false,
            'botLevelOverride': null,
            'language': 'he',
            'lastMessageAt': DateTime.now().toUtc().toIso8601String(),
            'lastMessagePreview': '',
            'lastMessageSender': null,
            'windowExpiresAt': DateTime.now().add(const Duration(hours: 24)).toUtc().toIso8601String(),
            'unreadCount': 0,
            'botTurnPhase': null,
            'openParkedQuestions': 0,
            ..._noMarks(),
          };
          _messages[id] = [];
          _joinPast();
        }
        final msg = _appendStaff(id, '${b['renderedBody'] ?? ''}', template: true);
        return {'conversationId': id, 'message': msg};
    }
    throw StateError('Unknown mock handler: $name');
  }


  // ── conversations state ──

  /// Replaces `"@now-45m"` / `"@now+20h"` / `"@now-1d2h"` in the data files with real times.
  Object? _resolveTimes(Object? v) {
    if (v is String && v.startsWith('@now')) {
      final sign = v.length > 4 && v[4] == '+' ? 1 : -1;
      var d = Duration.zero;
      for (final m in RegExp(r'(\d+)([dhm])').allMatches(v)) {
        final n = int.parse(m[1]!);
        d += switch (m[2]) { 'd' => Duration(days: n), 'h' => Duration(hours: n), _ => Duration(minutes: n) };
      }
      return DateTime.now().add(d * sign).toUtc().toIso8601String();
    }
    if (v is List) return <dynamic>[for (final e in v) _resolveTimes(e)];
    if (v is Map) return <String, dynamic>{for (final e in v.entries) e.key as String: _resolveTimes(e.value)};
    return v;
  }

  Future<Object?> _fresh(String relative) async => _resolveTimes(jsonDecode(jsonEncode(await _file(relative))));

  /// One load for every request that needs it: they start together, and none may answer before it is done.
  Future<void> _loadChats() => _chatsLoad ??= _readChats();

  Future<void> _readChats() async {
    for (final c in (await _fresh('conversations/list.json') as List).cast<Map<String, dynamic>>()) {
      c.putIfAbsent('customerBlacklisted', () => false);
      _chats[c['id'] as String] = {..._noMarks(), ...c};
      final row = _chats[c['id'] as String]!;
      for (final key in const ['pinnedBy', 'mutedBy']) {
        // `"@me"` in the data files is whoever is signed in.
        row[key] = [for (final s in row[key] as List) s == '@me' ? '${_member?['id']}' : '$s'];
      }
    }
    await _pastMock.load();
    _joinPast();
    _parked.addAll((await _fresh('conversations/parked_questions.json') as List).cast<Map<String, dynamic>>());
    _countParked();
  }

  static bool _parkedWaiting(Map<String, dynamic> q) => const {'open', 'reminded', 'escalated'}.contains(q['state']);

  Map<String, dynamic> _parkedById(String id) => _parked.where((q) => q['id'] == id).firstOrNull ?? (throw _Problem('parked_question_not_found'));

  /// Each conversation's count of waiting questions, as the server puts it on the inbox row.
  void _countParked() {
    for (final c in _chats.values) {
      c['openParkedQuestions'] = _parked.where((q) => q['conversationId'] == c['id'] && _parkedWaiting(q)).length;
    }
  }

  Future<List<Map<String, dynamic>>> _chatMessages(String id) async {
    if (_messages[id] != null) return _messages[id]!;
    List<Map<String, dynamic>> list = [];
    try {
      final page = await _fresh('conversations/messages/$id.json') as Map<String, dynamic>;
      // The stored files predate the client id of a send (BC-068), the file facts (BC-069) and voice note details
      // (BC-070): theirs are null. So are the reactions and quotes (BC-198); a quote is made from the id it answers.
      list = [
        for (final m in (page['messages'] as List).cast<Map<String, dynamic>>())
          {'clientId': null, 'audio': null, 'answersParkedQuestion': null, 'quoted': null, 'customerReaction': null, 'studioReaction': null, ...noMediaFacts, ...m},
      ];
      for (final m in list) {
        if (m['replyToWamid'] != null) m['quoted'] = _quoteOf(list.where((o) => o['whatsappMessageId'] == m['replyToWamid']).firstOrNull);
      }
    } catch (_) {
      // A conversation without a messages file starts empty.
    }
    list.sort((a, b) => (a['timestamp'] as String).compareTo(b['timestamp'] as String));
    return _messages[id] = list;
  }

  static Map<String, dynamic>? _quoteOf(Map<String, dynamic>? m) =>
      m == null ? null : {for (final key in const ['id', 'senderType', 'senderStaffName', 'type', 'body']) key: m[key]};

  /// What a send in [chat] with this [body] answers.
  Map<String, dynamic> _answers(String chat, Map body) {
    final wamid = body['replyToWamid'];
    return {'replyToWamid': wamid, 'quoted': wamid == null ? null : _quoteOf((_messages[chat] ?? const []).where((m) => m['whatsappMessageId'] == wamid).firstOrNull)};
  }

  /// How a conversation nobody marked stands in the inbox (BC-197).
  static Map<String, dynamic> _noMarks() => {'archivedAt': null, 'markedUnread': false, 'pinnedBy': <String>[], 'mutedBy': <String>[], 'pastChatId': null};

  /// A past chat belongs to the conversation of its number, as on the server (BC-202).
  void _joinPast() {
    final joined = _pastMock.join({for (final c in _chats.values) '${c['customerPhone']}': c['id'] as String});
    joined.forEach((conversation, past) => _chats[conversation]!['pastChatId'] = past);
  }

  void _setChat(String id, {String? status, Object? reason = _keep, String? control, String? pausedUntil}) {
    final c = _chats[id] ?? (throw _Problem('not_found'));
    if (status != null) c['status'] = status;
    if (!identical(reason, _keep)) c['staffCallReason'] = reason;
    if (control != null) {
      c['control'] = control;
      c['pausedUntil'] = control == 'paused' ? pausedUntil : null;
    }
  }

  static const Object _keep = Object();

  Map<String, dynamic> _appendMessage(String id, String sender, String body, {String type = 'text', String? clientId}) {
    final now = DateTime.now().toUtc().toIso8601String();
    final m = {
      'id': 'mock-${++_seq}',
      'direction': sender == 'customer' ? 'inbound' : 'outbound',
      'senderType': sender,
      'senderStaffId': sender == 'staff' ? 'st-mock' : null,
      'senderStaffName': sender == 'staff' ? 'נועה' : null,
      'type': type,
      'body': body,
      'mediaUrl': null,
      ...noMediaFacts,
      'audio': null,
      'status': sender == 'customer' ? null : 'sent',
      'timestamp': now,
      'replyToWamid': null,
      'quoted': null,
      'customerReaction': null,
      'studioReaction': null,
      'errorDetail': null,
      'seen': true,
      'mediaCategory': null,
      'whatsappMessageId': 'wamid.mock-$_seq',
      'appointmentId': null,
      'clientId': clientId,
      'answersParkedQuestion': null,
    };
    (_messages[id] ??= []).add(m);
    final c = _chats[id];
    if (c != null) {
      c['lastMessageAt'] = now;
      c['lastMessagePreview'] = body;
      c['lastMessageSender'] = sender;
      // A message from the customer or from staff brings the conversation back from the archive; the bot's own does not.
      if (sender != 'ai_bot') c['archivedAt'] = null;
    }
    return m;
  }

  Map<String, dynamic> _appendStaff(String id, String body, {bool template = false, String? clientId}) {
    if (!_messages.containsKey(id)) _messages[id] = [];
    return _appendMessage(id, 'staff', body, type: template ? 'template' : 'text', clientId: clientId);
  }

  ResponseBody _json(int status, Object? body) =>
      ResponseBody.fromString(jsonEncode(body), status, headers: {Headers.contentTypeHeader: ['application/json']});

  ResponseBody _problem(Map<String, dynamic> body) => ResponseBody.fromString(
    jsonEncode(body),
    (body['status'] as int?) ?? 500,
    headers: {Headers.contentTypeHeader: ['application/problem+json']},
  );

  @override
  void close({bool force = false}) {}
}

/// The file fields of a message that has no file (BC-069).
const Map<String, Object?> noMediaFacts = {
  'mediaDownloadUrl': null,
  'mediaMime': null,
  'mediaName': null,
  'mediaBytes': null,
  'mediaWidth': null,
  'mediaHeight': null,
};

class _Route {
  _Route({required this.method, required this.pattern, required this.status, required this.category, this.file, this.handler});
  final String method;
  final RegExp pattern;
  final int status;
  final String category;
  final String? file;
  final String? handler;
}

class _Problem implements Exception {
  _Problem(this.file, [this.detail]);
  final String file;

  /// Replaces the file's `detail`, where the answer has words of its own.
  final String? detail;
}
