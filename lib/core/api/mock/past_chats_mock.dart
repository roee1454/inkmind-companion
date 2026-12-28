/// The studio's WhatsApp chats from before INKMIND, for the offline (mock) API: listed, read, brought in and deleted for
/// the life of the app. The seed is `assets/mock/past_chats/list.json`.
class PastChatsMock {
  PastChatsMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  List<Map<String, dynamic>>? _chats;
  var _seq = 0;

  Future<void> load() async {
    if (_chats != null) return;
    final seed = (await _fresh('past_chats/list.json') as List).cast<Map<String, dynamic>>();
    _chats = [
      for (final c in seed) {...c, 'conversationId': null, 'messages': _sorted((c['messages'] as List).cast<Map<String, dynamic>>())},
    ];
  }

  bool get any => _chats!.isNotEmpty;

  static List<Map<String, dynamic>> _sorted(List<Map<String, dynamic>> messages) =>
      [...messages]..sort((a, b) => (a['sentAt'] as String).compareTo(b['sentAt'] as String));

  /// The number without its country code, so `052-…` and `+97252…` are the same one.
  static String _number(String phone) => phone.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp('^(972|0)'), '');

  /// Joins each chat to the conversation of its number. [conversations] are ids by phone; answers the past chat of each
  /// conversation that has one.
  Map<String, String> join(Map<String, String> conversations) {
    final byNumber = {for (final e in conversations.entries) _number(e.key): e.value};
    return {
      for (final c in _chats!)
        if (c['conversationId'] ??= byNumber[_number(c['phone'] as String)] case final String id) id: c['id'] as String,
    };
  }

  Map<String, dynamic> _byId(String? id) => _chats!.where((c) => c['id'] == id).firstOrNull ?? (throw const PastChatsMockProblem('past_chat_not_found'));

  static Map<String, dynamic> _row(Map<String, dynamic> c) {
    final messages = c['messages'] as List, last = messages.last as Map;
    return {
      for (final k in const ['id', 'name', 'profileName', 'phone', 'conversationId']) k: c[k],
      'messageCount': messages.length,
      'lastMessageAt': last['sentAt'],
      'lastMessageKind': last['kind'],
      'lastMessagePreview': last['body'],
      'lastMessageFromStudio': last['fromStudio'],
    };
  }

  /// [join] ties what came in to the conversations that are here already.
  Object? handle(String name, Map<String, dynamic> body, Map<String, String> params, {required void Function() join}) {
    final chats = _chats!;
    switch (name) {
      case 'past.list':
        final q = (params['q.q'] ?? '').trim().toLowerCase(), digits = _number(q);
        final found = [
          for (final c in chats)
            if (c['conversationId'] == null &&
                (q.isEmpty || '${c['name'] ?? ''} ${c['profileName'] ?? ''}'.toLowerCase().contains(q) || digits.isNotEmpty && _number(c['phone'] as String).contains(digits)))
              _row(c),
        ]..sort((a, b) => (b['lastMessageAt'] as String).compareTo(a['lastMessageAt'] as String));
        final from = int.parse(params['q.cursor'] ?? '0'), to = from + int.parse(params['q.limit'] ?? '50');
        return {'items': found.skip(from).take(to - from).toList(), 'total': found.length, 'nextCursor': to < found.length ? '$to' : null};
      case 'past.get':
        return _row(_byId(params['id']));
      case 'past.messages':
        final all = _byId(params['id'])['messages'] as List<Map<String, dynamic>>;
        final before = params['q.before'];
        final end = before == null ? all.length : all.indexWhere((m) => m['id'] == before);
        final start = (end - int.parse(params['q.limit'] ?? '50')).clamp(0, end);
        return {'messages': all.sublist(start, end), 'hasMore': start > 0};
      case 'past.import':
        var added = 0;
        final phones = <String>{};
        for (final c in (body['chats'] as List).cast<Map<String, dynamic>>()) {
          final phone = c['phone'] as String;
          phones.add(phone);
          var chat = chats.where((x) => x['phone'] == phone).firstOrNull;
          if (chat == null) chats.add(chat = {'id': 'past-${++_seq}', 'phone': phone, 'conversationId': null, 'messages': <Map<String, dynamic>>[]});
          chat['name'] = c['name'] ?? chat['name'];
          chat['profileName'] = c['profileName'] ?? chat['profileName'];
          final here = chat['messages'] as List<Map<String, dynamic>>, ids = {for (final m in here) m['id']};
          final fresh = [
            for (final m in (c['messages'] as List).cast<Map<String, dynamic>>())
              if (!ids.contains(m['key'])) {'id': m['key'], 'fromStudio': m['fromStudio'], 'kind': m['kind'], 'body': m['body'] ?? '', 'sentAt': m['sentAt']},
          ];
          added += fresh.length;
          chat['messages'] = _sorted([...here, ...fresh]);
        }
        join();
        return {
          'chats': phones.length,
          'addedMessages': added,
          'joined': chats.where((c) => phones.contains(c['phone']) && c['conversationId'] != null).length,
        };
      case 'past.remove':
        chats.remove(_byId(params['id']));
      case 'past.removeAll':
        chats.removeWhere((c) => c['conversationId'] == null);
    }
    return null;
  }
}

class PastChatsMockProblem implements Exception {
  const PastChatsMockProblem(this.file);

  /// The file under `assets/mock/errors/`.
  final String file;
}
