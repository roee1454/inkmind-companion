import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'background_service_io.dart' if (dart.library.js_interop) 'background_service_stub.dart' as impl;

/// Keeps the app's connection to the server alive when the app is in the background or closed, so notifications still
/// arrive without a push service (Android only: a foreground service with a permanent notification).
abstract interface class BackgroundService {
  bool get available;

  /// Starts the service (a no-op when it already runs). [apiBaseUrl] is where it listens.
  Future<void> start({required String apiBaseUrl});

  /// Stops it (sign-out).
  Future<void> stop();

  /// Hands the service the access token the app holds, so it need not refresh by itself while the app is running.
  void sendAccessToken(String token);

  /// Tells the service the app is alive and whether it is on screen; sent every few seconds while the app runs.
  void beat({required bool onScreen});

  /// What the service asks the app for: a fresh access token (the app refreshes, then sends it with [sendAccessToken]).
  void onTokenRequested(void Function() handler);

  /// What the service sends when its isolate is up: the app answers with its token and a beat right away (the ones sent
  /// before the isolate listens are lost).
  void onServiceReady(void Function() handler);

  /// Asks the system, once, to let the service run unrestricted in the background. False when it is already allowed or
  /// the system has no such setting.
  Future<bool> requestUnrestrictedBattery();
}

final backgroundServiceProvider = Provider<BackgroundService>((ref) => impl.createBackgroundService());
