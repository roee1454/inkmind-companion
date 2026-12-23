/// The notifications routes of the offline (mock) API: newest-first list with a kind filter and paging, the unread count,
/// mark as read and delete by ids, by kind or for everything. State lives for the life of the app.
///
/// The seed is `assets/mock/notifications/list.json` (a preset can replace it with `files`, or generate it with `dataset`).
/// Like the server, the list is shared by the whole team and an action takes exactly one selector.
class NotificationsMock {
  NotificationsMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  final List<Map<String, dynamic>> _items = [];
  Future<void>? _loading;

  /// One load, which every call waits for: a request that arrives while the seed is still being read must not find the
  /// store half empty.
  Future<void> _load() => _loading ??= _read();

  Future<void> _read() async {
    final seed =
        ((await _fresh('notifications/list.json')
                    as Map<String, dynamic>)['items']
                as List)
            .cast<Map<String, dynamic>>();
    _items
      ..addAll(seed)
      ..sort(_newestFirst);
  }

  static int _newestFirst(Map<String, dynamic> a, Map<String, dynamic> b) {
    final byTime = (b['createdAt'] as String).compareTo(
      a['createdAt'] as String,
    );
    return byTime != 0
        ? byTime
        : (b['id'] as String).compareTo(a['id'] as String);
  }

  /// Answers one of the notifications routes (`notifications.list`, ...). Throws [NotificationsMockProblem] for an error answer.
  Future<Object?> handle(
    String name,
    Map<String, dynamic> body,
    Map<String, String> params,
  ) async {
    await _load();
    switch (name) {
      case 'notifications.list':
        final kind = params['q.kind'];
        final rows = [
          for (final n in _items)
            if (kind == null || n['kind'] == kind) n,
        ];
        final limit = (int.tryParse(params['q.limit'] ?? '') ?? 100).clamp(
          1,
          500,
        );
        final offset = int.tryParse(params['q.cursor'] ?? '') ?? 0;
        return {
          'items': rows.skip(offset).take(limit).toList(),
          'nextCursor': offset + limit < rows.length
              ? '${offset + limit}'
              : null,
        };
      case 'notifications.unread':
        final kind = params['q.kind'];
        return {
          'count': _items
              .where(
                (n) => n['read'] != true && (kind == null || n['kind'] == kind),
              )
              .length,
        };
      case 'notifications.read':
        final hit = _select(body);
        var affected = 0;
        for (final n in hit) {
          if (n['read'] != true) {
            n['read'] = true;
            affected++;
          }
        }
        return {'affected': affected};
      case 'notifications.deleteMany':
        final hit = _select(body).toSet();
        _items.removeWhere(hit.contains);
        return {'affected': hit.length};
      case 'notifications.deleteOne':
        final before = _items.length;
        _items.removeWhere((n) => n['id'] == params['id']);
        if (_items.length == before)
          throw NotificationsMockProblem('notification_not_found');
        return null;
    }
    throw StateError('Unknown notifications mock handler: $name');
  }

  /// The notifications a selector applies to. Exactly one of `ids`, `kind`, `all`, as on the server.
  List<Map<String, dynamic>> _select(Map<String, dynamic> body) {
    final given = [
      for (final k in const ['ids', 'kind', 'all'])
        if (body[k] != null) k,
    ];
    if (given.length != 1)
      throw NotificationsMockProblem('notification_selector_invalid');
    return switch (given.single) {
      'ids' => [
        for (final n in _items)
          if ((body['ids'] as List).contains(n['id'])) n,
      ],
      'kind' => [
        for (final n in _items)
          if (n['kind'] == body['kind']) n,
      ],
      _ => List.of(_items),
    };
  }
}

/// An error answer: [file] names `assets/mock/errors/<file>.json`.
class NotificationsMockProblem implements Exception {
  NotificationsMockProblem(this.file);
  final String file;
}
