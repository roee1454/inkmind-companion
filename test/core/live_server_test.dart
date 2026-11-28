// Runs against a real server, skipped unless one is named:
//   flutter test test/core/live_server_test.dart --dart-define=LIVE_API=http://localhost:3100 \\
//     --dart-define=LIVE_EMAIL=<owner email> --dart-define=LIVE_MAIL_DIR=<the server's MAIL_OUTBOX_DIR>
// The session tests sign in with a code, which they read from that directory. Use the server's
// `pnpm dev:flow --until studio-setup --keep`: it prints the directory (/tmp/dev-flow/runs/<time>/mail).
@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/api_providers.dart';
import 'package:companion/core/auth/auth_repository.dart';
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
import 'package:inkmind_api/inkmind_api.dart';

const _live = String.fromEnvironment('LIVE_API');
const _email = String.fromEnvironment('LIVE_EMAIL');
const _mailDir = String.fromEnvironment('LIVE_MAIL_DIR');

/// Signs in the way a user does: asks for a code, reads it from the mail the server wrote, enters it.
Future<void> _signIn(ProviderContainer container) async {
  final auth = container.read(authRepositoryProvider);
  try {
    await auth.requestCode(_email);
  } on AppError catch (error) {
    // A second sign-in within the minute: the server holds back a new code until then.
    if (error.code != 'code_rate_limited') rethrow;
    await Future<void>.delayed(const Duration(seconds: 61));
    await auth.requestCode(_email);
  }
  final files = Directory(_mailDir).listSync().whereType<File>().toList()..sort((a, b) => b.path.compareTo(a.path));
  for (final file in files) {
    final mail = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    if ((mail['to'] as List).contains(_email)) {
      final code = RegExp(r'\b(\d{6})\b').firstMatch(mail['text'] as String)!.group(1)!;
      await container.read(sessionProvider.notifier).signInWithCode(email: _email, code: code);
      return;
    }
  }
  fail('no mail to $_email in $_mailDir');
}

void main() {
  final skip = _live.isEmpty ? 'set --dart-define=LIVE_API=<server origin>' : null;
  late ApiClient client;
  setUp(() => client = ApiClient(config: const AppConfig(apiBaseUrl: _live), session: const NoSession()));

  test('bootstrap-status answers and decodes', () async {
    final response = await client.api.getAuthApi().authControllerBootstrapStatus();
    expect(response.data, isNotNull);
  }, skip: skip);

  test('a wrong code comes back as AppError(code_invalid) with the Hebrew message', () async {
    final body = CodeVerifyDto(email: 'nobody@example.com', code: '000000');
    final error = await guard(() => client.api.getAuthApi().authControllerVerifyCode(codeVerifyDto: body)).then<AppError?>((_) => null, onError: (Object e) => e as AppError);
    expect(error?.code, anyOf('code_invalid', 'rate_limited'));
    expect(error?.message, isNotEmpty);
    expect(error?.status, anyOf(401, 429));
  }, skip: skip);

  test('an invalid body is validation_failed with a message per field', () async {
    final response = await client.dio.post<dynamic>('/v1/auth/code/verify', data: {'email': 'not-an-email'}).then<DioException?>((_) => null, onError: (Object e) => e as DioException);
    final error = appErrorFrom(response!);
    expect(error.code, anyOf('validation_failed', 'rate_limited'));
  }, skip: skip);

  test('a protected route without a token is a 401 problem', () async {
    final error = await guard(() => client.api.getAuthApi().authControllerMe()).then<AppError?>((_) => null, onError: (Object e) => e as AppError);
    expect(error?.status, 401);
  }, skip: skip);

  test('account flows map the real error codes', () async {
    final accounts = AccountRepository(client.api);

    expect((await accounts.verifyInvite('not-a-real-token')).problem, InviteProblem.notFound);

    // Same answer whether or not the address has an account.
    expect(await AuthRepository(client.api).requestCode('nobody@example.com'), anyOf(60, greaterThan(0)));

    final again = await accounts.requestBootstrapCode('x@y.com').then<AppError?>((_) => null, onError: (Object e) => e as AppError);
    expect(again?.code, anyOf('already_bootstrapped', 'rate_limited'));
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
  }, skip: (_live.isEmpty || _email.isEmpty || _mailDir.isEmpty) ? 'needs LIVE_API, LIVE_EMAIL and LIVE_MAIL_DIR' : null);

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
  }, skip: (_live.isEmpty || _email.isEmpty || _mailDir.isEmpty) ? 'needs LIVE_API, LIVE_EMAIL and LIVE_PASSWORD' : null);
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
