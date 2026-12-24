import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart' show PlatformException;
import 'package:passkeys/authenticator.dart';
import 'package:passkeys/types.dart';

import '../../errors/app_error.dart';
import 'associated_domain_io.dart' if (dart.library.js_interop) 'associated_domain_web.dart';

/// What the device (or browser) can do with passkeys. The server's options go in as JSON and the signed answer comes
/// back as JSON, so nothing else in the app knows the WebAuthn types.
abstract interface class PasskeyPlatform {
  /// True when this device can create and use a passkey protected by Face ID, a fingerprint or the screen lock.
  Future<bool> isSupported();

  /// `navigator.credentials.create` for the server's registration options.
  Future<Map<String, dynamic>> create(Map<String, dynamic> options);

  /// `navigator.credentials.get` for the server's sign-in options.
  Future<Map<String, dynamic>> get(Map<String, dynamic> options);
}

/// The person closed the system dialog. Not an error to show.
const passkeyCancelled = AppError(code: 'passkey_cancelled', message: 'הפעולה בוטלה.');

const _failed = AppError(code: 'passkey_failed', message: 'לא הצלחנו להשתמש בזיהוי הביומטרי במכשיר הזה. נסו שוב.');

/// The real thing: the `passkeys` plugin (Credential Manager on Android, AuthenticationServices on iOS, WebAuthn in a browser).
class DevicePasskeyPlatform implements PasskeyPlatform {
  DevicePasskeyPlatform({PasskeyAuthenticator? authenticator, this._associated = hasAssociatedDomains})
    : _authenticator = authenticator ?? PasskeyAuthenticator();

  final PasskeyAuthenticator _authenticator;
  final Future<bool> Function() _associated;

  @override
  Future<bool> isSupported() async {
    try {
      final availability = _authenticator.getAvailability();
      if (kIsWeb) return (await availability.web()).hasPasskeySupport;
      return switch (defaultTargetPlatform) {
        TargetPlatform.android => (await availability.android()).hasPasskeySupport,
        TargetPlatform.iOS => (await availability.iOS()).hasPasskeySupport && await _associated(),
        _ => false,
      };
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> options) => _run(() async {
    final response = await _authenticator.register(RegisterRequestType.fromJson(options));
    return response.toJson();
  });

  @override
  Future<Map<String, dynamic>> get(Map<String, dynamic> options) => _run(() async {
    final request = AuthenticateRequestType.fromJson(options, preferImmediatelyAvailableCredentials: false);
    final response = await _authenticator.authenticate(request);
    return response.toJson();
  });

  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PasskeyAuthCancelledException {
      throw passkeyCancelled;
    } on ExcludeCredentialsCanNotBeRegisteredException {
      throw const AppError(code: 'passkey_exists', message: 'כבר הפעלתם זיהוי ביומטרי במכשיר הזה.');
    } on NoCredentialsAvailableException {
      throw const AppError(code: 'passkey_none', message: 'לא נמצא מפתח במכשיר הזה. התחברו עם Google והפעילו אותו בהרשאות.');
    } on DomainNotAssociatedException {
      throw const AppError(code: 'passkey_domain', message: 'הכניסה הביומטרית עדיין לא זמינה בגרסה הזו של האפליקציה. אפשר להמשיך להיכנס עם Google.');
    } on AuthenticatorException {
      throw _failed;
    } on FormatException {
      throw _failed;
    } on PlatformException {
      // The plugin passes on the iOS codes it has no exception for (`failed`, `unknown`, `notHandled`, ...).
      throw _failed;
    }
  }
}

/// Offline mode (`MOCK_API`): no system dialog, the answers are canned and the mock server accepts them.
class MockPasskeyPlatform implements PasskeyPlatform {
  @override
  Future<bool> isSupported() async => true;

  @override
  Future<Map<String, dynamic>> create(Map<String, dynamic> options) async => {'id': 'mock-passkey', 'type': 'public-key'};

  @override
  Future<Map<String, dynamic>> get(Map<String, dynamic> options) async => {'id': 'mock-passkey', 'type': 'public-key'};
}
