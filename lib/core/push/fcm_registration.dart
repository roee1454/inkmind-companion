import 'dart:async';

import 'package:flutter/foundation.dart';

import 'devices_repository.dart';
import 'push_platform.dart';

/// Keeps the server told of this iPhone's Firebase token, from one sign-in to its sign-out.
class FcmRegistration {
  FcmRegistration(this._platform, this._devices);

  final PushPlatform _platform;
  final DevicesRepository _devices;
  StreamSubscription<String>? _renewed;
  bool _asking = false;
  bool _registered = false;
  bool _stopped = false;

  /// Registers the token unless that is done or under way. Safe to call often: a failure is simply tried again.
  Future<void> sync() async {
    if (_asking || _registered) return;
    _asking = true;
    try {
      _renewed ??= _platform.renewedFcmTokens.listen((token) => unawaited(_send(token)), onError: _log);
      final token = await _platform.fcmToken();
      if (token != null) await _send(token);
    } on Object catch (error) {
      _log(error);
    } finally {
      _asking = false;
    }
  }

  Future<void> _send(String token) async {
    // An answer that comes after the sign-out would give the next person this one's token.
    if (_stopped) return;
    _registered = false;
    try {
      await _devices.registerFcm(token);
      _registered = true;
    } on Object catch (error) {
      _log(error);
    }
  }

  void _log(Object error) => debugPrint('push registration failed: $error');

  void stop() {
    _stopped = true;
    unawaited(_renewed?.cancel());
  }
}
