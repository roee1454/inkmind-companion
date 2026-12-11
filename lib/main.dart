import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'features/auth/widgets/mock_preset_picker.dart';

void main() {
  // Real paths, not `#/...`: the links the server mails (`/invite?token=...`) are plain paths.
  usePathUrlStrategy();
  // In the offline mode the host restarts the app when another mock preset is picked; otherwise it is a plain scope.
  runApp(const MockPresetHost(child: InkmindApp()));
}
