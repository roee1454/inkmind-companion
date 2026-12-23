import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'analytics_models.dart';

/// What the analytics page asks the server. The server counts; this only reads.
class AnalyticsRepository {
  AnalyticsRepository(this._api);
  final InkmindApi _api;

  AnalyticsApi get _analytics => _api.getAnalyticsApi();

  Future<InquiriesReport> inquiries(AnalyticsPeriod period) => guard(
    () async => InquiriesReport.fromDto((await _analytics.analyticsControllerInquiries(period: period.wire)).data!),
  );

  Future<SourceLinks> sourceLinks() =>
      guard(() async => SourceLinks.fromDto((await _analytics.analyticsControllerSourceLinks()).data!));
}

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepository(ref.watch(apiClientProvider).api),
);
