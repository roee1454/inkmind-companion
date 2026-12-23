/// The analytics route of the offline (mock) API. The seed, `assets/mock/analytics/inquiries.json`, holds a ready report
/// per period, with the sums of every list agreeing with its totals, and two more for studios that are just starting:
///
/// - a studio with no customers answers the empty report;
/// - a studio with under ten customers answers the report of three inquiries, where nothing can be concluded yet;
/// - any other studio answers the report of the period asked for.
///
/// The period's dates are set to end now.
class AnalyticsMock {
  AnalyticsMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  static const _days = {'30d': 30, '90d': 90, '365d': 365};

  Future<Object?> handle(String name, Map<String, String> params) async {
    if (name != 'analytics.inquiries') return null;
    final seed = await _fresh('analytics/inquiries.json') as Map<String, dynamic>;
    final customers = ((await _fresh('customers/list.json') as Map<String, dynamic>)['items'] as List).length;
    final period = _days.containsKey(params['q.period']) ? params['q.period']! : '30d';
    final key = customers == 0
        ? 'empty'
        : customers < 10
        ? 'few'
        : period;
    final now = DateTime.now().toUtc();
    return {
      ...seed[key] as Map<String, dynamic>,
      'period': {
        'from': now.subtract(Duration(days: _days[period]!)).toIso8601String(),
        'to': now.toIso8601String(),
        'days': _days[period],
      },
    };
  }
}
