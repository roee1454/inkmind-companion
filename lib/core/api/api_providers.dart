import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import 'api_client.dart';
import 'mock/mock_presets.dart';
import 'session_tokens.dart';

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment);

final sessionTokensProvider = Provider<TokenHolder>((ref) => TokenHolder());

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(config: ref.watch(appConfigProvider), session: ref.watch(sessionTokensProvider), mockPreset: ref.watch(mockPresetIdProvider)),
);
