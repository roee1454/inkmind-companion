import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_chrome.dart';

const _key = 'theme_mode';

/// The storage of the choice. Null in tests and anywhere nothing is persisted; `main` provides the real one.
final themePrefsProvider = Provider<SharedPreferences?>((ref) => null);

/// Light, dark or follow the system. A notifier because the playground and the settings page toggle it; every change
/// is saved and, on the web, mirrored to the page behind the canvas (background and browser bar colour).
final themeModeProvider = Provider<ValueNotifier<ThemeMode>>((ref) {
  final prefs = ref.watch(themePrefsProvider);
  final mode = ValueNotifier(
    ThemeMode.values.asNameMap()[prefs?.getString(_key)] ?? ThemeMode.system,
  );
  void onChange() {
    prefs?.setString(_key, mode.value.name);
    applyThemeChrome(mode.value);
  }

  mode.addListener(onChange);
  ref.onDispose(() {
    mode.removeListener(onChange);
    mode.dispose();
  });
  return mode;
});
