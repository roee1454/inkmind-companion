/// The access tokens an AI assistant works with, for the offline (mock) API: listed newest first, made and revoked for the
/// life of the app.
///
/// The seed, `assets/mock/settings/access_tokens.json`, names each access after its assistant only; the day it was made is
/// added here, as the app and the server name them ("Claude · 19.12.26"). No assistant can really connect to the mock, so
/// connecting a chat app stays at "waiting".
class AccessTokensMock {
  AccessTokensMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  List<Map<String, dynamic>>? _tokens;
  var _seq = 0;

  Future<Object?> handle(String name, Map<String, dynamic> body, Map<String, String> params) async {
    final tokens = _tokens ??= [
      for (final t in (await _fresh('settings/access_tokens.json') as List).cast<Map<String, dynamic>>())
        {...t, 'id': 'mock-token-${++_seq}', 'prefix': 'ink_demo', 'name': _dated(t['name'] as String, t['createdAt'] as String)},
    ];
    switch (name) {
      case 'tokens.list':
        return tokens;
      case 'tokens.create':
        final now = DateTime.now().toUtc();
        final days = body['expiresInDays'] as int?;
        final made = <String, dynamic>{
          'id': 'mock-token-${++_seq}',
          'prefix': 'ink_demo',
          'name': body['name'],
          'access': body['access'] ?? 'read',
          'createdAt': now.toIso8601String(),
          'lastUsedAt': null,
          'expiresAt': days == null ? null : now.add(Duration(days: days)).toIso8601String(),
          'revokedAt': null,
        };
        tokens.insert(0, made);
        return {...made, 'token': 'ink_demo-example-only-not-a-real-access-$_seq'};
      case 'tokens.revoke':
        final token = tokens.where((t) => t['id'] == params['id'] && t['revokedAt'] == null).firstOrNull;
        if (token == null) throw const AccessTokensMockProblem('access_token_not_found');
        token['revokedAt'] = DateTime.now().toUtc().toIso8601String();
    }
    return null;
  }

  static String _dated(String name, String createdAt) {
    final d = DateTime.parse(createdAt).toLocal();
    return '$name · ${d.day}.${d.month}.${d.year % 100}';
  }
}

class AccessTokensMockProblem implements Exception {
  const AccessTokensMockProblem(this.file);

  /// The file under `assets/mock/errors/`.
  final String file;
}
