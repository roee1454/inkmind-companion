import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local_notifier_io.dart' if (dart.library.js_interop) 'local_notifier_stub.dart' as impl;

/// Notifications the app shows itself, with no push service: on Android, the realtime stream tells the running app
/// what happened and the app puts it in the system tray. (The iPhone app needs none: iOS shows its pushes.)
abstract interface class LocalNotifier {
  /// False on every platform but Android.
  bool get available;

  /// Prepares the channel; [onTap] gets the payload of a notification the user tapped while the app was running.
  Future<void> init({required void Function(String payload) onTap});

  /// The payload of the notification whose tap started the app, if any.
  Future<String?> launchPayload();

  Future<void> show({required int id, required String title, required String body, required String payload});
}

final localNotifierProvider = Provider<LocalNotifier>((ref) => impl.createLocalNotifier());
