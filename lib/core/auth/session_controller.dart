import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';
import '../api/session_tokens.dart';
import '../errors/app_error.dart';
import 'auth_repository.dart';
import '../../app/theme_mode.dart' show themePrefsProvider;
import '../../features/auth/state/biometric_offer.dart';
import 'passkeys/passkey_service.dart';
import 'session.dart';
import 'token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => kIsWeb ? const CookieTokenStore() : SecureTokenStore());

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider).api));

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Owns who is signed in: restores the session at startup, signs in and out, and refreshes the access token.
class SessionController extends Notifier<SessionState> {
  late final AuthRepository _auth = ref.read(authRepositoryProvider);
  late final TokenStore _store = ref.read(tokenStoreProvider);
  late final TokenHolder _tokens = ref.read(sessionTokensProvider);

  Future<void>? _restoring;
  Future<bool>? _refreshing;

  @override
  SessionState build() {
    _tokens.refresher = refresh;
    Future.microtask(restore);
    return const SessionLoading();
  }

  /// Looks for a session from before the app was closed. Safe to call again; it runs once until [retryRestore].
  Future<void> restore() => _restoring ??= _restore();

  Future<void> retryRestore() {
    _restoring = null;
    state = const SessionLoading();
    return restore();
  }

  Future<void> _restore() async {
    final stored = await _store.read();
    if (stored == null && !_store.usesCookie) {
      state = const SignedOut();
      return;
    }
    try {
      await adopt(await _auth.refresh(stored));
    } on AppError catch (error) {
      if (error.code == AppError.network.code || (error.status ?? 0) >= 500) {
        state = SessionUnavailable(error);
      } else {
        // A stored token that is now dead means the session ended. On web there is nothing stored to compare:
        // a rejected cookie is most often just a visitor who never signed in, so no "expired" notice.
        await _signOutLocally(expired: stored != null);
      }
    }
  }

  Future<void> signInWithCode({required String email, required String code}) async {
    final session = await _auth.verifyCode(email: email, code: code);
    // A member who signs in with the mail code and has no passkey yet is offered Face ID or a fingerprint, unless they
    // said "not now" on this device. Asked before the session is adopted, so the router shows the page in the same step.
    if (await _shouldOfferBiometric(session)) ref.read(biometricOfferPendingProvider.notifier).offer();
    await adopt(session);
  }

  Future<bool> _shouldOfferBiometric(AuthSession session) async {
    try {
      if (ref.read(themePrefsProvider)?.getBool(biometricOfferDismissedKey) ?? false) return false;
      if (!await ref.read(passkeySupportedProvider.future)) return false;
      _tokens.accessToken = session.accessToken;
      return (await ref.read(passkeyRepositoryProvider).list()).isEmpty;
    } on Object {
      // The offer is a courtesy: never let it stand in the way of signing in.
      return false;
    }
  }

  /// Signs in with a passkey (Face ID, a fingerprint or the screen lock). Throws when the person cancels.
  Future<void> signInWithPasskey() async => adopt(await ref.read(passkeyServiceProvider).signIn());

  /// Takes a session another flow produced (first-owner setup, invite acceptance).
  Future<void> adopt(AuthSession session) async {
    _tokens.accessToken = session.accessToken;
    final refreshToken = session.refreshToken;
    if (refreshToken != null) await _store.write(refreshToken);
    state = SignedIn(session.staff);
  }

  Future<void> logout() async {
    try {
      await _auth.logout(await _store.read());
    } on AppError {
      // Signing out must work offline; the token expires on its own.
    }
    await _signOutLocally(userInitiated: true);
  }

  /// One refresh at a time: requests that fail together share the same attempt.
  Future<bool> refresh() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<bool> _refresh() async {
    final stored = await _store.read();
    if (stored == null && !_store.usesCookie) {
      await _signOutLocally(expired: true);
      return false;
    }
    try {
      await adopt(await _auth.refresh(stored));
      return true;
    } on AppError catch (error) {
      // A rejected token ends the session; a network or server failure keeps it, the next request will try again.
      if (error.code != AppError.network.code && (error.status ?? 0) < 500) await _signOutLocally(expired: true);
      return false;
    }
  }

  Future<void> _signOutLocally({bool expired = false, bool userInitiated = false}) async {
    _tokens.accessToken = null;
    await _store.clear();
    state = SignedOut(expired: expired, userInitiated: userInitiated);
  }
}
