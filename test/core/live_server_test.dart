// Runs against a real server, skipped unless one is named:
//   flutter test test/core/live_server_test.dart --dart-define=LIVE_API=http://localhost:3100 \\
//     --dart-define=LIVE_EMAIL=<owner email> --dart-define=LIVE_REFRESH_TOKEN=<a refresh token of that member>
// The session tests start from that refresh token (there is no emailed code to sign in with any more). Use the server's
// `pnpm dev:flow --until studio-setup --keep`; the owner's refresh token is in its database (`refresh_tokens`) only as
// a hash, so mint one with the harness (`ctx.signIn`) or take one from a real sign-in. A refresh token works once, so run
// one session test per token (--plain-name).
@Timeout(Duration(minutes: 3))
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/auth/token_store.dart';
import 'package:companion/features/auth/data/account_repository.dart';
import 'package:companion/features/onboarding/data/onboarding_models.dart';
import 'package:companion/features/onboarding/data/onboarding_repository.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:companion/core/studio/studio_repository.dart';
import 'package:companion/core/api/problem_mapper.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';

const _live = String.fromEnvironment('LIVE_API');
const _email = String.fromEnvironment('LIVE_EMAIL');
const _refreshToken = String.fromEnvironment('LIVE_REFRESH_TOKEN');

/// Signs in from a refresh token the caller brought: the session starts as it does when the app is reopened.
Future<void> _signIn(ProviderContainer container) async {
  await container.read(tokenStoreProvider).write(_refreshToken);
  await container.read(sessionProvider.notifier).restore();
  expect(container.read(sessionProvider), isA<SignedIn>(), reason: 'LIVE_REFRESH_TOKEN was not accepted');
}

void main() {
  final skip = _live.isEmpty ? 'set --dart-define=LIVE_API=<server origin>' : null;
  late ApiClient client;
  setUp(() => client = ApiClient(config: const AppConfig(apiBaseUrl: _live), session: const NoSession()));

  test('bootstrap-status answers and decodes', () async {
    final response = await client.api.getAuthApi().authControllerBootstrapStatus();
    expect(response.data, isNotNull);
  }, skip: skip);

  test('a protected route without a token is a 401 problem', () async {
    final error = await guard(() => client.api.getAuthApi().authControllerMe()).then<AppError?>((_) => null, onError: (Object e) => e as AppError);
    expect(error?.status, 401);
  }, skip: skip);

  test('account flows map the real error codes', () async {
    final accounts = AccountRepository(client.api);

    expect((await accounts.verifyInvite('not-a-real-token')).problem, InviteProblem.notFound);

  }, skip: skip);

  test('the onboarding calls work against the real server', () async {
    final container = ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: _live)),
      tokenStoreProvider.overrideWithValue(_MemoryStore()),
    ]);
    addTearDown(container.dispose);
    await container.read(sessionProvider.notifier).restore();
    await _signIn(container);
    final me = (container.read(sessionProvider) as SignedIn).staff;
    final repo = container.read(onboardingRepositoryProvider);

    expect(await repo.gaps(), isA<List<OnboardingGap>>());
    final before = await repo.profile(me.id);
    expect(before.phone, isNotEmpty);

    // Save a new set of hours and read it back: Sunday to Thursday, 10:00 to 19:00.
    final windows = [for (var d = 0; d < 5; d++) WorkWindow(dayOfWeek: d, start: const TimeOfDay(hour: 10, minute: 0), end: const TimeOfDay(hour: 19, minute: 0))];
    await repo.saveProfile(me.id, workHours: windows);
    final after = await repo.profile(me.id);
    expect(after.workHours.map((w) => w.dayOfWeek), [0, 1, 2, 3, 4]);
    expect(WorkWindow.format(after.workHours.first.start), '10:00');

    // An empty list of hours is refused with the server's message.
    final refused = await repo.saveProfile(me.id, workHours: const []).then<AppError?>((_) => null, onError: (Object e) => e as AppError);
    expect(refused?.status, anyOf(400, 422));

    expect(await repo.calendarConnected(me.id), isFalse);
    final connect = await repo.calendarAuthUrl(me.id).then<Object>((url) => url, onError: (Object e) => e);
    expect(connect, anyOf(isA<String>(), isA<AppError>()));

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final invite = await repo.inviteMember(name: 'Wizard Test', email: 'wizard$stamp@example.com', role: InviteRole.staff);
    expect(invite.inviteUrl, contains('/invite?token='));

    await repo.complete();
  }, skip: (_live.isEmpty || _email.isEmpty || _refreshToken.isEmpty) ? 'needs LIVE_API, LIVE_EMAIL and LIVE_REFRESH_TOKEN' : null);

  test('a real session: sign in, survive a restart, call a protected route, sign out', () async {
    final store = _MemoryStore();
    ProviderContainer start() => ProviderContainer(overrides: [
      appConfigProvider.overrideWithValue(const AppConfig(apiBaseUrl: _live)),
      tokenStoreProvider.overrideWithValue(store),
    ]);

    final first = start();
    await first.read(sessionProvider.notifier).restore();
    expect(first.read(sessionProvider), isA<SignedOut>());
    await _signIn(first);
    final signedIn = first.read(sessionProvider) as SignedIn;
    expect(signedIn.staff.email, _email);
    expect(store.token, isNotNull, reason: 'the refresh token is kept for the next start');
    expect(await first.read(studioRepositoryProvider).isOnboardingCompleted(), isA<bool>());
    first.dispose();

    // "Restart": a new container with only the stored token.
    final second = start();
    await second.read(sessionProvider.notifier).restore();
    expect(second.read(sessionProvider), isA<SignedIn>());
    expect((second.read(sessionProvider) as SignedIn).staff.email, _email);

    // A request with an expired access token refreshes by itself and succeeds.
    second.read(sessionTokensProvider).accessToken = 'not-a-valid-token';
    expect(await second.read(studioRepositoryProvider).isOnboardingCompleted(), isA<bool>());

    await second.read(sessionProvider.notifier).logout();
    expect(second.read(sessionProvider), isA<SignedOut>());
    expect(store.token, isNull);
    second.dispose();
  }, skip: (_live.isEmpty || _email.isEmpty || _refreshToken.isEmpty) ? 'needs LIVE_API, LIVE_EMAIL and LIVE_REFRESH_TOKEN' : null);
}

class _MemoryStore implements TokenStore {
  String? token;
  @override
  bool get usesCookie => false;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String refreshToken) async => token = refreshToken;
  @override
  Future<void> clear() async => token = null;
}
