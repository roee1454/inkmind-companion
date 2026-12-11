import 'package:companion/app/theme_mode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('starts from the saved choice and saves every change', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'dark'});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [themePrefsProvider.overrideWithValue(prefs)]);
    addTearDown(c.dispose);
    final mode = c.read(themeModeProvider);
    expect(mode.value, ThemeMode.dark);
    mode.value = ThemeMode.light;
    expect(prefs.getString('theme_mode'), 'light');
  });

  test('follows the system when nothing is saved or storage is absent', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(themeModeProvider).value, ThemeMode.system);
  });
}
