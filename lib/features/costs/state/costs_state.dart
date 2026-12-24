import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/cost_models.dart';
import '../data/costs_repository.dart';

/// The page as last loaded; [offline] when the last refresh failed and this is what was kept.
class CostsState {
  const CostsState({required this.month, this.offline = false, this.refreshing = false, this.opening});
  final CostsMonth month;
  final bool offline;
  final bool refreshing;

  /// Another month (`YYYY-MM`) that is on its way while [month] is still shown.
  final String? opening;
}

final costsProvider = AsyncNotifierProvider<CostsController, CostsState>(CostsController.new, retry: (_, _) => null);

class CostsController extends AsyncNotifier<CostsState> {
  CostsRepository get _repo => ref.read(costsRepositoryProvider);

  /// The month on screen, `YYYY-MM`; null is the current month (the server decides which that is).
  String? _shown;

  /// Counts the requests, so an answer that a later one overtook is dropped.
  int _turn = 0;

  @override
  Future<CostsState> build() async => CostsState(month: await _repo.month(_shown));

  /// The month asked for before anything was loaded; null is the current one.
  String? get chosen => _shown;

  /// Opens [key] (`YYYY-MM`), the [current] month or one that has ended. What is on screen stays until the new month is
  /// here; when it does not come, the page stays where it was and the reason is thrown.
  Future<void> open(String key, {required bool current}) async {
    final month = current ? null : key;
    final turn = ++_turn;
    final before = state.value;
    if (before == null) {
      _shown = month;
      state = const AsyncLoading();
      return _replace(() => _repo.month(month));
    }
    state = AsyncData(CostsState(month: before.month, offline: before.offline, opening: key));
    try {
      final opened = await _repo.month(month);
      if (turn != _turn) return;
      _shown = month;
      state = AsyncData(CostsState(month: opened));
    } on AppError {
      if (turn != _turn) return;
      state = AsyncData(CostsState(month: before.month, offline: before.offline));
      rethrow;
    }
  }

  /// Reloads what the server has without blanking the page.
  Future<void> reload() => _replace(() => _repo.month(_shown));

  /// Asks the server to fetch from Anthropic and Meta now.
  Future<void> refreshFromProviders() async {
    final current = state.value;
    if (current != null) state = AsyncData(CostsState(month: current.month, refreshing: true));
    await _replace(() => _repo.refresh(_shown));
  }

  Future<void> _replace(Future<CostsMonth> Function() load) async {
    final turn = ++_turn;
    final previous = state.value;
    try {
      final month = await load();
      if (turn == _turn) state = AsyncData(CostsState(month: month));
    } on AppError catch (e) {
      if (turn != _turn) return;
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
