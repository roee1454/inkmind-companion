import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'cost_models.dart';

/// What the costs page asks the server. The server computes every figure; this only reads and saves the budgets.
class CostsRepository {
  CostsRepository(this._api);
  final InkmindApi _api;

  CostsApi get _costs => _api.getCostsApi();

  /// The month `YYYY-MM`; the current one when null.
  Future<CostsMonth> month(String? month) =>
      guard(() async => CostsMonth.fromDto((await _costs.costsControllerMonthly(month: month)).data!));

  /// Asks Anthropic and Meta again now.
  Future<CostsMonth> refresh(String? month) =>
      guard(() async => CostsMonth.fromDto((await _costs.costsControllerRefresh(month: month)).data!));

  Future<CostSettings> saveSettings(CostSettings s) => guard(() async {
    final res = await _costs.costsControllerUpdateSettings(
      costSettingsDto: CostSettingsDto(
        claudeBudget: s.claudeBudget,
        whatsappBudget: s.whatsappBudget,
        usdRate: s.usdRate,
        usdRateAuto: s.usdRateAuto,
        groqPaidPlan: s.groqPaidPlan,
      ),
    );
    return costSettingsFromDto(res.data!);
  });
}

final costsRepositoryProvider = Provider<CostsRepository>((ref) => CostsRepository(ref.watch(apiClientProvider).api));
