import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';

/// What a reset wipes. [id] is the scope the server takes.
enum DevResetScope {
  conversations(
    'conversations',
    'היסטוריית שיחות',
    'כל השיחות וההודעות. הלקוחות נשארים.',
  ),
  customers(
    'customers',
    'לקוחות',
    'כל הלקוחות, ביחד עם השיחות, התורים, הפרויקטים והתשלומים שלהם.',
  ),
  appointments(
    'appointments',
    'תורים',
    'כל התורים. הלקוחות והפרויקטים נשארים.',
  ),
  projects(
    'projects',
    'פרויקטים',
    'כל הפרויקטים, ביחד עם התורים והתשלומים שלהם. הלקוחות נשארים.',
  ),
  payments('payments', 'תשלומים', 'כל התשלומים. הפרויקטים והתורים נשארים.');

  const DevResetScope(this.id, this.label, this.consequence);

  final String id;
  final String label;
  final String consequence;
}

/// The development-only reset calls. The server answers 403 on a deployment that has them off, and `/v1/dev-tools` says so
/// first, so the buttons never show there. These two routes are not in the generated client, so they use Dio directly.
class DevToolsRepository {
  DevToolsRepository(this._client);

  final ApiClient _client;

  /// False on any failure: the buttons are a convenience and must never block the page.
  Future<bool> enabled() async {
    try {
      final res = await _client.dio.get<Map<String, dynamic>>('/v1/dev-tools');
      return res.data?['enabled'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> reset(DevResetScope scope) => guard(
    () => _client.dio.post<void>(
      '/v1/dev-tools/reset',
      data: {'scope': scope.id},
    ),
  );
}

final devToolsRepositoryProvider = Provider<DevToolsRepository>(
  (ref) => DevToolsRepository(ref.watch(apiClientProvider)),
);

final devToolsEnabledProvider = FutureProvider<bool>(
  (ref) => ref.watch(devToolsRepositoryProvider).enabled(),
);
