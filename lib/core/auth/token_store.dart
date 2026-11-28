import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the refresh token survives a restart.
abstract interface class TokenStore {
  /// True on web: the refresh token is an httpOnly cookie the browser sends itself, so there is nothing to store.
  bool get usesCookie;

  Future<String?> read();
  Future<void> write(String refreshToken);
  Future<void> clear();
}

/// Keychain on iOS, encrypted preferences on Android.
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  static const _key = 'refresh_token';
  final FlutterSecureStorage _storage;

  @override
  bool get usesCookie => false;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String refreshToken) => _storage.write(key: _key, value: refreshToken);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Web: the cookie does the work.
class CookieTokenStore implements TokenStore {
  const CookieTokenStore();

  @override
  bool get usesCookie => true;

  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String refreshToken) async {}

  @override
  Future<void> clear() async {}
}
