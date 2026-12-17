import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/cost_models.dart';
import '../data/costs_repository.dart';

/// The month on screen, `YYYY-MM`; null is the current month (the server decides which that is).
class CostsMonthChoice extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? month) => state = month;
}

final costsMonthChoiceProvider = NotifierProvider<CostsMonthChoice, String?>(CostsMonthChoice.new);

/// The card in front: 0 is the summary, then Claude, WhatsApp and Groq. The tabs and the carousel both follow it.
class CostsCardIndex extends Notifier<int> {
  @override
  int build() => 0;
  void set(int i) => state = i;
}

final costsCardIndexProvider = NotifierProvider<CostsCardIndex, int>(CostsCardIndex.new);

/// The page as last loaded; [offline] when the last refresh failed and this is what was kept.
class CostsState {
  const CostsState({required this.month, this.offline = false, this.refreshing = false});
  final CostsMonth month;
  final bool offline;
  final bool refreshing;
}

final costsProvider = AsyncNotifierProvider<CostsController, CostsState>(CostsController.new, retry: (_, _) => null);

class CostsController extends AsyncNotifier<CostsState> {
  CostsRepository get _repo => ref.read(costsRepositoryProvider);

  @override
  Future<CostsState> build() async => CostsState(month: await _repo.month(ref.watch(costsMonthChoiceProvider)));

  /// Reloads what the server has without blanking the page.
  Future<void> reload() => _replace(() => _repo.month(ref.read(costsMonthChoiceProvider)));

  /// Asks the server to fetch from Anthropic and Meta now.
  Future<void> refreshFromProviders() async {
    final current = state.value;
    if (current != null) state = AsyncData(CostsState(month: current.month, refreshing: true));
    await _replace(() => _repo.refresh(ref.read(costsMonthChoiceProvider)));
  }

  Future<void> _replace(Future<CostsMonth> Function() load) async {
    final previous = state.value;
    try {
      state = AsyncData(CostsState(month: await load()));
    } on AppError catch (e) {
      if (previous == null) {
        state = AsyncError(e, StackTrace.current);
      } else {
        state = AsyncData(CostsState(month: previous.month, offline: true));
      }
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
  }

  /// Saves the budgets; throws an [AppError] for the sheet to show. The page reloads with the new budgets.
  Future<void> saveSettings(CostSettings settings) async {
    await _repo.saveSettings(settings);
    await reload();
  }
}
