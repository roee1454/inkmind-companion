import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/display_look.dart';
import 'theme_mode.dart';

const _key = 'display_look';

/// The look and motion chosen on the display page. Saved on this device with every change: the opening and the sign-in
/// screens need it before anyone is signed in. web/index.html reads the same entry.
final displayLookProvider = Provider<ValueNotifier<DisplayLook>>((ref) {
  final prefs = ref.watch(themePrefsProvider);
  final look = ValueNotifier(DisplayLook.decode(prefs?.getString(_key)));
  void save() => prefs?.setString(_key, look.value.encode());

  look.addListener(save);
  ref.onDispose(() {
    look.removeListener(save);
    look.dispose();
  });
  return look;
});
