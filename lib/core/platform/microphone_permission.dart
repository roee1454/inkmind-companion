import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'microphone_permission_io.dart'
    if (dart.library.js_interop) 'microphone_permission_web.dart'
    as impl;

/// Where the app stands with recording audio (voice notes) on this device.
enum MicrophonePermission {
  /// Allowed. On the web this means the browser reports the site's microphone as allowed.
  granted,

  /// Not decided yet, or the browser will not say: asking opens the system dialog.
  undecided,

  /// Refused. Only the device (or browser) settings can change it.
  blocked,

  /// No microphone, or no way to record in this browser.
  unsupported,
}

/// Asking for, and checking, the microphone permission. A seam so tests need no device.
abstract interface class MicrophonePermissionService {
  /// The current state. Never opens a dialog.
  Future<MicrophonePermission> status();

  /// Opens the system's own dialog (and releases the microphone right after) and resolves to what the user chose.
  /// Call it straight from a tap, before any `await`: browsers drop requests that do not come from a gesture.
  Future<MicrophonePermission> request();

  /// Opens the device settings page of the app. False when there is none to open (the web).
  Future<bool> openSettings();
}

final microphonePermissionServiceProvider =
    Provider<MicrophonePermissionService>(
      (ref) => impl.createMicrophonePermissionService(),
    );

/// The permission as the app sees it. Re-read on demand (the settings card does it when the app returns to the front).
class MicrophonePermissionController
    extends AsyncNotifier<MicrophonePermission> {
  @override
  Future<MicrophonePermission> build() =>
      ref.read(microphonePermissionServiceProvider).status();

  Future<void> refresh() async {
    final next = await ref.read(microphonePermissionServiceProvider).status();
    if (ref.mounted) state = AsyncData(next);
  }

  Future<MicrophonePermission> request() async {
    final result = await ref
        .read(microphonePermissionServiceProvider)
        .request();
    if (ref.mounted) state = AsyncData(result);
    return result;
  }

  Future<bool> openSettings() =>
      ref.read(microphonePermissionServiceProvider).openSettings();
}

final microphonePermissionProvider =
    AsyncNotifierProvider<MicrophonePermissionController, MicrophonePermission>(
      MicrophonePermissionController.new,
    );
