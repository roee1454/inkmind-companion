import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/errors/app_error.dart';

import '../support/fakes.dart';

({ProviderContainer container, FakeAuthRepository auth, MemoryTokenStore store}) _make({String? stored, bool cookie = false}) {
  final auth = FakeAuthRepository();
  final store = MemoryTokenStore(token: stored, usesCookie: cookie);
  final container = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(auth), tokenStoreProvider.overrideWithValue(store)]);
  addTearDown(container.dispose);
  return (container: container, auth: auth, store: store);
}

SessionController _controller(ProviderContainer c) => c.read(sessionProvider.notifier);

void main() {
  test('starts loading, then signed out when nothing is stored (mobile makes no call)', () async {
    final t = _make();
    expect(t.container.read(sessionProvider), isA<SessionLoading>());
    await _controller(t.container).restore();
    expect(t.container.read(sessionProvider), isA<SignedOut>());
    expect(t.auth.calls, isEmpty);
  });

  test('a stored refresh token signs in and rotates the stored token', () async {
    final t = _make(stored: 'old');
    t.auth.onRefresh = (_) => sessionOf(access: 'a2', refresh: 'new');
    await _controller(t.container).restore();
    expect(t.container.read(sessionProvider), isA<SignedIn>());
    expect(t.container.read(sessionTokensProvider).accessToken, 'a2');
    expect(t.store.token, 'new');
    expect(t.auth.calls, ['refresh:old']);
  });

  test('a rejected stored token signs out and forgets it', () async {
    final t = _make(stored: 'dead');
    t.auth.onRefresh = (_) => throw rejected;
    await _controller(t.container).restore();
    expect(t.container.read(sessionProvider), isA<SignedOut>());
    expect(t.store.token, isNull);
  });

  test('a visitor on web with no session starts signed out, without the expired notice', () async {
    final t = _make(cookie: true);
    t.auth.onRefresh = (_) => throw rejected;
    await _controller(t.container).restore();
    final state = t.container.read(sessionProvider);
    expect(state, isA<SignedOut>());
    expect((state as SignedOut).expired, isFalse);
  });

  test('a stored token that is rejected starts signed out with the expired notice', () async {
    final t = _make(stored: 'dead');
    t.auth.onRefresh = (_) => throw rejected;
    await _controller(t.container).restore();
    expect((t.container.read(sessionProvider) as SignedOut).expired, isTrue);
  });

  test('no connection at startup is unavailable, not signed out, and the token is kept', () async {
    final t = _make(stored: 'keep');
    t.auth.onRefresh = (_) => throw AppError.network;
    await _controller(t.container).restore();
    expect(t.container.read(sessionProvider), isA<SessionUnavailable>());
    expect(t.store.token, 'keep');
    t.auth.onRefresh = (_) => sessionOf();
    await _controller(t.container).retryRestore();
    expect(t.container.read(sessionProvider), isA<SignedIn>());
  });

  test('web asks the server on every start, because the cookie holds the token', () async {
    final t = _make(cookie: true);
    t.auth.onRefresh = (_) => sessionOf(refresh: null);
    await _controller(t.container).restore();
    expect(t.auth.calls, ['refresh:null']);
    expect(t.container.read(sessionProvider), isA<SignedIn>());
    expect(t.store.token, isNull, reason: 'no refresh token comes back in the body on web');
  });

  test('a right code signs in and stores the refresh token; a wrong one throws and changes nothing', () async {
    final t = _make();
    await _controller(t.container).restore();
    t.auth.verifyError = const AppError(code: 'code_invalid', message: 'הקוד שגוי או שפג תוקפו. בקשו קוד חדש.', status: 401);
    await expectLater(_controller(t.container).signInWithCode(email: 'a@b.c', code: '000000'), throwsA(isA<AppError>()));
    expect(t.container.read(sessionProvider), isA<SignedOut>());
    t.auth.verifyError = null;
    await _controller(t.container).signInWithCode(email: 'a@b.c', code: '123456');
    expect(t.container.read(sessionProvider), isA<SignedIn>());
    expect(t.store.token, 'refresh-1');
  });

  test('logout clears the token, the access token and the state, even when the server cannot be reached', () async {
    final t = _make(stored: 'r');
    await _controller(t.container).restore();
    await _controller(t.container).logout();
    expect(t.container.read(sessionProvider), isA<SignedOut>());
    expect(t.store.token, isNull);
    expect(t.container.read(sessionTokensProvider).accessToken, isNull);
    expect(t.auth.calls, contains('logout'));
  });

  test('requests that fail together share one refresh', () async {
    final t = _make(stored: 'r');
    await _controller(t.container).restore();
    t.auth.calls.clear();
    final tokens = t.container.read(sessionTokensProvider);
    final results = await Future.wait([tokens.refresh(), tokens.refresh(), tokens.refresh()]);
    expect(results, [true, true, true]);
    expect(t.auth.calls, ['refresh:refresh-1'], reason: 'one call for three callers');
  });

  test('a refresh the server rejects ends the session; a network failure keeps it', () async {
    final t = _make(stored: 'r');
    await _controller(t.container).restore();
    final tokens = t.container.read(sessionTokensProvider);

    t.auth.onRefresh = (_) => throw AppError.network;
    expect(await tokens.refresh(), isFalse);
    expect(t.container.read(sessionProvider), isA<SignedIn>());

    t.auth.onRefresh = (_) => throw rejected;
    expect(await tokens.refresh(), isFalse);
    expect(t.container.read(sessionProvider), isA<SignedOut>());
    expect(t.store.token, isNull);
  });

  test('a session taken from another flow (setup, invite) is adopted like a sign-in', () async {
    final t = _make();
    await _controller(t.container).restore();
    await _controller(t.container).adopt(sessionOf(access: 'x', refresh: 'y'));
    expect(t.container.read(sessionProvider), isA<SignedIn>());
    expect(t.store.token, 'y');
  });
}

