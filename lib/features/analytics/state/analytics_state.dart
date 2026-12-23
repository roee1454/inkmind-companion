import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/analytics_models.dart';
import '../data/analytics_repository.dart';

/// The period on screen.
class AnalyticsPeriodChoice extends Notifier<AnalyticsPeriod> {
  @override
  AnalyticsPeriod build() => AnalyticsPeriod.days30;
  void set(AnalyticsPeriod period) => state = period;
}

final analyticsPeriodProvider = NotifierProvider<AnalyticsPeriodChoice, AnalyticsPeriod>(AnalyticsPeriodChoice.new);

/// The page as last loaded; [offline] when the last refresh failed and this is what was kept.
class AnalyticsState {
  const AnalyticsState({required this.report, this.offline = false});
  final InquiriesReport report;
  final bool offline;
}

final analyticsProvider = AsyncNotifierProvider<AnalyticsController, AnalyticsState>(
  AnalyticsController.new,
  retry: (_, _) => null,
);

class AnalyticsController extends AsyncNotifier<AnalyticsState> {
  AnalyticsRepository get _repo => ref.read(analyticsRepositoryProvider);

  @override
  Future<AnalyticsState> build() async =>
      AnalyticsState(report: await _repo.inquiries(ref.watch(analyticsPeriodProvider)));

  /// Reloads the period on screen without blanking the page; a failure keeps what was shown.
  Future<void> refresh() async {
    final previous = state.value;
    try {
      state = AsyncData(AnalyticsState(report: await _repo.inquiries(ref.read(analyticsPeriodProvider))));
    } on AppError catch (e) {
      state = previous == null
          ? AsyncError(e, StackTrace.current)
          : AsyncData(AnalyticsState(report: previous.report, offline: true));
    }
  }

  Future<void> retry() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
  }
}

/// The tracked links, read when the sheet opens.
final sourceLinksProvider = FutureProvider.autoDispose<SourceLinks>(
  (ref) => ref.watch(analyticsRepositoryProvider).sourceLinks(),
  retry: (_, _) => null,
);
