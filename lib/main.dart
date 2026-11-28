import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  // Real paths, not `#/...`: the links the server mails (`/invite?token=...`) are plain paths.
  usePathUrlStrategy();
  runApp(const ProviderScope(child: InkmindApp()));
}
