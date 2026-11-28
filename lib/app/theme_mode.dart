import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark or follow the system. A notifier because the playground toggles it.
final themeModeProvider = Provider<ValueNotifier<ThemeMode>>((ref) {
  final mode = ValueNotifier(ThemeMode.system);
  ref.onDispose(mode.dispose);
  return mode;
});
