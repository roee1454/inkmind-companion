import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme_mode.dart' show themePrefsProvider;
import '../../api/api_providers.dart';
import '../session.dart';
import 'google_browser.dart';
import 'google_sign_in_errors.dart';
import 'google_sign_in_repository.dart';

final googleSignInRepositoryProvider = Provider<GoogleSignInRepository>((ref) => GoogleSignInRepository(ref.watch(apiClientProvider)));

final googleBrowserProvider = Provider<GoogleBrowser>((ref) => ref.watch(appConfigProvider).useMockApi ? MockGoogleBrowser() : SystemGoogleBrowser());

final googleSignInServiceProvider = Provider<GoogleSignInService>(
  (ref) => GoogleSignInService(ref.watch(googleSignInRepositoryProvider), ref.watch(googleBrowserProvider), ref.watch(themePrefsProvider)),
);

/// Sign-in with Google, PKCE included: the verifier is made here, only its hash goes to the server, and the verifier
/// itself is shown only when the one-time code comes back. A code read off the return link is useless without it.
class GoogleSignInService {
  GoogleSignInService(this._repository, this._browser, this._prefs);

  static const _verifierKey = 'google_pkce_verifier';
  static const _returnPathKey = 'google_return_path';

  final GoogleSignInRepository _repository;
  final GoogleBrowser _browser;
  final SharedPreferences? _prefs;

  /// Runs the whole round trip. On the web the page leaves for Google and [completeReturn] finishes on `/auth/google`.
  /// [returnPath] is the page the person was on their way to: the web app starts anew after Google, so it is kept on the
  /// device for [takeReturnPath]. Throws an [AppError]: [googleCancelled] when the person closed Google's page.
  Future<AuthSession> signIn({String? returnPath}) async {
    final verifier = _newVerifier();
    final url = await _repository.start(codeChallenge: _challenge(verifier), returnTo: kIsWeb ? 'web' : 'app');
    if (kIsWeb) {
      await _prefs?.setString(_verifierKey, verifier);
      // Always written or removed: a try that was given up must not send the next one to its page.
      returnPath == null ? await _prefs?.remove(_returnPathKey) : await _prefs?.setString(_returnPathKey, returnPath);
    }
    final Uri back;
    try {
      back = await _browser.open(url);
    } on PlatformException catch (e) {
      // flutter_web_auth_2 reports a closed sheet as CANCELED.
      throw e.code == 'CANCELED' ? googleCancelled : googleSignInError('google_error');
    }
    return _finish(back.queryParameters, verifier);
  }

  /// The web app's `/auth/google` page: trades the code with the verifier kept before the page left.
  Future<AuthSession> completeReturn(Map<String, String> query) async {
    final verifier = _prefs?.getString(_verifierKey);
    await _prefs?.remove(_verifierKey);
    if (verifier == null) throw googleSignInError('invalid_state');
    return _finish(query, verifier);
  }

  /// The page the person was on their way to when the web app left for Google. Answers once.
  String? takeReturnPath() {
    final path = _prefs?.getString(_returnPathKey);
    _prefs?.remove(_returnPathKey);
    return path;
  }

  Future<AuthSession> _finish(Map<String, String> query, String verifier) {
    final error = query['error'];
    final code = query['code'];
    if (error != null || code == null) throw googleSignInError(error ?? 'google_error');
    return _repository.exchange(code: code, codeVerifier: verifier);
  }

  static String _newVerifier() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(32, (_) => random.nextInt(256))).replaceAll('=', '');
  }

  static String _challenge(String verifier) => base64UrlEncode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', '');
}
