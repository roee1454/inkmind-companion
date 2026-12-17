import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme_mode.dart' show themePrefsProvider;
import '../../api/api_providers.dart';
import '../../errors/app_error.dart';
import '../session.dart';
import 'passkey_platform.dart';
import 'passkey_repository.dart';

final passkeyPlatformProvider = Provider<PasskeyPlatform>(
  (ref) => ref.watch(appConfigProvider).useMockApi ? MockPasskeyPlatform() : DevicePasskeyPlatform(),
);

final passkeyRepositoryProvider = Provider<PasskeyRepository>((ref) => PasskeyRepository(ref.watch(apiClientProvider)));

final passkeyDeviceStoreProvider = Provider<PasskeyDeviceStore>((ref) => PasskeyDeviceStore(ref.watch(themePrefsProvider)));

final passkeyServiceProvider = Provider<PasskeyService>(
  (ref) => PasskeyService(ref.watch(passkeyPlatformProvider), ref.watch(passkeyRepositoryProvider), ref.watch(passkeyDeviceStoreProvider)),
);

/// The id of the passkey this device made, kept here so that sign-in can name it: with a named passkey the system asks for
/// Face ID or the fingerprint at once instead of listing every account, security key and password manager.
class PasskeyDeviceStore {
  PasskeyDeviceStore(this._prefs);

  static const _key = 'passkey_credential_id';

  final SharedPreferences? _prefs;
  String? _memory;

  String? get credentialId => _prefs?.getString(_key) ?? _memory;

  void remember(String id) {
    _memory = id;
    _prefs?.setString(_key, id);
  }
}

/// Whether this device can use a passkey at all (Face ID, fingerprint or screen lock, in the app or in the browser).
final passkeySupportedProvider = FutureProvider<bool>((ref) => ref.watch(passkeyPlatformProvider).isSupported());

/// The two ceremonies, from the server's options to the server's verdict.
class PasskeyService {
  PasskeyService(this._platform, this._repository, this._device);

  final PasskeyPlatform _platform;
  final PasskeyRepository _repository;
  final PasskeyDeviceStore _device;

  /// Signs in with a passkey on this device. Throws [passkeyCancelled] when the person closes the dialog.
  Future<AuthSession> signIn() async {
    final ceremony = await _repository.loginOptions(credentialId: _device.credentialId);
    final response = await _platform.get(ceremony.options);
    return _repository.loginVerify(challengeId: ceremony.challengeId, response: response);
  }

  /// Creates a passkey on this device for the signed-in member.
  Future<Passkey> register() async {
    final options = await _repository.registerOptions();
    final response = await _platform.create(options);
    final passkey = await _repository.registerVerify(response: response, deviceName: deviceName());
    if (response['id'] case final String id) _device.remember(id);
    return passkey;
  }

  /// How the list names this device. The server only sees what is sent here.
  static String deviceName() {
    if (kIsWeb) return 'דפדפן';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'iPhone',
      TargetPlatform.android => 'אנדרואיד',
      _ => 'מחשב',
    };
  }
}

/// True when [error] is the person closing the system dialog, which needs no message.
bool isPasskeyCancelled(Object error) => error is AppError && error.code == passkeyCancelled.code;
