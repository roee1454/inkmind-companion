import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/theme_mode.dart';
import 'features/auth/widgets/mock_preset_picker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Real paths, not `#/...`: the links the server mails (`/invite?token=...`) are plain paths.
  usePathUrlStrategy();
  // In the offline mode the host restarts the app when another mock preset is picked; otherwise it is a plain scope.
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(overrides: [themePrefsProvider.overrideWithValue(prefs)], child: const MockPresetHost(child: InkmindApp())));
}
