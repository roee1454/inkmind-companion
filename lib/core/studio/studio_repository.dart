import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../api/api_providers.dart';
import '../api/problem_mapper.dart';

/// The studio's own settings that several features need.
class StudioRepository {
  StudioRepository(this._api);

  final InkmindApi _api;

  /// Whether the studio has finished the first-run setup.
  Future<bool> isOnboardingCompleted() =>
      guard(() async => (await _api.getSettingsApi().studioSettingsControllerGet()).data!.onboardingCompleted);
}

final studioRepositoryProvider = Provider<StudioRepository>((ref) => StudioRepository(ref.watch(apiClientProvider).api));
