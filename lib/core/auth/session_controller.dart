import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';
import '../api/session_tokens.dart';
import '../errors/app_error.dart';
import 'auth_repository.dart';
import 'google/google_sign_in_service.dart';
import 'passkeys/passkey_service.dart';
import 'session.dart';
import 'token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => kIsWeb ? const CookieTokenStore() : SecureTokenStore());

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider).api));

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Whether the signed-in member is an owner or an admin: what decides which pages the navigation lists.
final isAdminProvider = Provider<bool>((ref) {
  final session = ref.watch(sessionProvider);
  return session is SignedIn && session.staff.isAdmin;
});

/// The signed-in member's id; null while nobody is signed in.
final myStaffIdProvider = Provider<String?>((ref) {
  final session = ref.watch(sessionProvider);
  return session is SignedIn ? session.staff.id : null;
});

/// The signed-in member's name; null while nobody is signed in.
final myNameProvider = Provider<String?>((ref) {
  final session = ref.watch(sessionProvider);
  return session is SignedIn ? session.staff.name : null;
});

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

  /// Signs in with a passkey (Face ID, a fingerprint or the screen lock). Throws when the person cancels.
  Future<void> signInWithPasskey() async => adopt(await ref.read(passkeyServiceProvider).signIn());

  /// Signs in with Google, and on the web opens [returnPath] afterwards. Throws [googleCancelled] when the person closes
  /// Google's page.
  Future<void> signInWithGoogle({String? returnPath}) async =>
      adopt(await ref.read(googleSignInServiceProvider).signIn(returnPath: returnPath));

  /// The web app came back from Google on `/auth/google` with [query] (`code` or `error`).
  Future<void> completeGoogleReturn(Map<String, String> query) async =>
      adopt(await ref.read(googleSignInServiceProvider).completeReturn(query));

  /// The signed-in member's details changed (their name and phone on the wizard's details step).
  void updateStaff(SessionStaff staff) {
    if (state is SignedIn) state = SignedIn(staff);
  }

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
