import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/auth_interceptor.dart';
import 'package:companion/core/api/session_tokens.dart';

import 'fake_adapter.dart';

class _Session implements SessionTokens {
  _Session(this._script);
  final ScriptedSession _script;

  @override
  String? get accessToken => _script.token;

  @override
  Future<bool> refresh() async {
    _script.refreshCalls++;
    if (_script.refreshResult) _script.token = _script.tokenAfterRefresh;
    return _script.refreshResult;
  }
}

({Dio dio, FakeAdapter adapter, ScriptedSession session}) _setup(List<(int, Object?)> responses, {ScriptedSession? session}) {
  final script = session ?? ScriptedSession(token: 'old');
  final adapter = FakeAdapter(responses);
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;
  dio.interceptors.add(AuthInterceptor(dio: dio, session: _Session(script)));
  return (dio: dio, adapter: adapter, session: script);
}

void main() {
  test('adds the bearer token to protected routes only', () async {
    final s = _setup([(200, {}), (200, {})]);
    await s.dio.get<dynamic>('/v1/customers');
    await s.dio.post<dynamic>('/v1/auth/code/verify');
    expect(s.adapter.sentHeaders[0]['Authorization'], 'Bearer old');
    expect(s.adapter.sentHeaders[1].containsKey('Authorization'), isFalse);
  });

  test('a 401 refreshes once and replays the request with the new token', () async {
    final s = _setup([(401, {'code': 'token_invalid'}), (200, {'ok': true})]);
    final response = await s.dio.get<dynamic>('/v1/customers');
    expect(response.data, {'ok': true});
    expect(s.session.refreshCalls, 1);
    expect(s.adapter.requests, hasLength(2));
    expect(s.adapter.sentHeaders[1]['Authorization'], 'Bearer fresh');
  });

  test('a 401 after the replay is returned, not retried again', () async {
    final s = _setup([(401, {'code': 'token_invalid'}), (401, {'code': 'token_invalid'})]);
    await expectLater(s.dio.get<dynamic>('/v1/customers'), throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)));
    expect(s.session.refreshCalls, 1);
    expect(s.adapter.requests, hasLength(2));
  });

  test('when refreshing fails the original 401 comes back and nothing is replayed', () async {
    final s = _setup([(401, {'code': 'token_invalid'})], session: ScriptedSession(token: 'old', refreshResult: false));
    await expectLater(s.dio.get<dynamic>('/v1/customers'), throwsA(isA<DioException>()));
    expect(s.session.refreshCalls, 1);
    expect(s.adapter.requests, hasLength(1));
  });

  test('a 401 from a public auth route (wrong code) never triggers a refresh', () async {
    final s = _setup([(401, {'code': 'code_invalid'})]);
    await expectLater(s.dio.post<dynamic>('/v1/auth/code/verify'), throwsA(isA<DioException>()));
    expect(s.session.refreshCalls, 0);
  });

  test('/v1/auth/me is protected: it carries the token and may refresh', () async {
    final s = _setup([(401, {}), (200, {'id': 'u1'})]);
    await s.dio.get<dynamic>('/v1/auth/me');
    expect(s.adapter.sentHeaders[0]['Authorization'], 'Bearer old');
    expect(s.session.refreshCalls, 1);
  });

  test('passkey list, register and remove carry the token; passkey sign-in does not', () async {
    final s = _setup([(200, {}), (200, {}), (200, {}), (200, {})]);
    await s.dio.get<dynamic>('/v1/auth/passkeys');
    await s.dio.post<dynamic>('/v1/auth/passkeys/register/options');
    await s.dio.delete<dynamic>('/v1/auth/passkeys/p1');
    await s.dio.post<dynamic>('/v1/auth/passkeys/login/options');
    expect(s.adapter.sentHeaders[0]['Authorization'], 'Bearer old');
    expect(s.adapter.sentHeaders[1]['Authorization'], 'Bearer old');
    expect(s.adapter.sentHeaders[2]['Authorization'], 'Bearer old');
    expect(s.adapter.sentHeaders[3].containsKey('Authorization'), isFalse);
  });
}
