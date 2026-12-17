import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/device_apis.dart';
import 'theme_mode.dart' show themePrefsProvider;

const _key = 'keep_screen_awake';

/// Whether the person asked to keep the screen on while the app is open (for the studio tablet or phone on a stand). Kept per
/// device in the app's preferences; off by default.
class KeepAwakeController extends Notifier<bool> {
  @override
  bool build() => ref.watch(themePrefsProvider)?.getBool(_key) ?? false;

  Future<void> set(bool on) async {
    state = on;
    await ref.read(themePrefsProvider)?.setBool(_key, on);
    await ref.read(deviceApisProvider).keepAwake(on);
  }
}

final keepAwakeProvider = NotifierProvider<KeepAwakeController, bool>(KeepAwakeController.new);
