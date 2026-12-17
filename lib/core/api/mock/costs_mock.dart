/// The monthly-costs routes of the offline (mock) API. The seed, `assets/mock/costs/monthly.json`, is one running month
/// seen on its 17th day; this fits it to the month asked for, so the page always opens on the real current month:
///
/// - the current month keeps the seed's figures, with its daily bars cut (or repeated) to today's date;
/// - a month that has ended shows the seed carried to the month's end, with nothing left to forecast and no free-plan
///   windows;
/// - a month that has not begun answers `cost_month_in_future`, like the server.
///
/// The settings (budgets, the dollar rate, Groq's plan) live for the life of the app. The seed's exchange rate stands
/// for the Bank of Israel's; with the daily rate switched off the page shows the saved one.
class CostsMock {
  CostsMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  Map<String, dynamic>? _settings;

  Future<Object?> handle(String name, Map<String, dynamic> body, Map<String, String> params) async {
    final seed = await _fresh('costs/monthly.json') as Map<String, dynamic>;
    _settings ??= Map<String, dynamic>.of(seed['settings'] as Map<String, dynamic>);
    switch (name) {
      case 'costs.monthly':
      case 'costs.refresh':
        return _month(seed, params['q.month']);
      case 'costs.settings':
        _settings = {..._settings!, ...body};
        return _settings;
    }
    return null;
  }

  Map<String, dynamic> _month(Map<String, dynamic> seed, String? asked) {
    final now = DateTime.now();
    final current = DateTime(now.year, now.month);
    final parts = asked?.split('-');
    final month = parts == null ? current : DateTime(int.parse(parts[0]), int.parse(parts[1]));
    if (month.isAfter(current)) throw const CostsMockProblem('cost_month_in_future');
    final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    final days = DateTime(month.year, month.month + 1, 0).day;
    final running = month == current;
    final today = running ? now.day : null;
    final seedToday = seed['today'] as int;
    // A month that has ended is the seed's pace carried to its last day.
    final scale = running ? 1.0 : days / (seed['elapsedDays'] as num);
    int money(Object? v) => ((v as num) * scale).round();
    String state(int amount, int? budget) => budget == null
        ? 'none'
        : amount > budget
        ? 'over'
        : amount >= budget * 0.8
        ? 'warn'
        : 'ok';

    List<Map<String, dynamic>> daily(List<dynamic> seedDays) => [
      for (var d = 1; d <= (today ?? days); d++)
        {...seedDays[(d - 1) % seedDays.length] as Map<String, dynamic>, 'day': d},
    ];
    String? date(Object? seedDate) {
      if (seedDate is! String) return null;
      final day = int.parse(seedDate.substring(8)).clamp(1, days);
      return '$key-${day.toString().padLeft(2, '0')}';
    }

    final s = _settings!;
    final budgets = {'claude': s['claudeBudget'] as int, 'whatsapp': s['whatsappBudget'] as int};
    final providers = [
      for (final p in (seed['providers'] as List).cast<Map<String, dynamic>>())
        () {
          final b = budgets[p['provider']];
          final budget = b == null || b == 0 ? null : b;
          final amount = money(p['amount']);
          return <String, dynamic>{
            ...p,
            'amount': amount,
            'budget': budget,
            'forecast': running ? p['forecast'] : amount,
            'budgetState': running && budget != null && p['budgetState'] != 'none' ? p['budgetState'] : state(amount, budget),
            'overSince': budget != null && amount > budget ? date(p['overSince']) : null,
            'projectedOverOn': running ? date(p['projectedOverOn']) : null,
            'lines': [
              for (final l in (p['lines'] as List).cast<Map<String, dynamic>>())
                {...l, 'amount': l['amount'] == null ? null : money(l['amount'])},
            ],
            'allowances': running
                ? [
                    for (final a in (p['allowances'] as List).cast<Map<String, dynamic>>())
                      {
                        ...a,
                        if (a['key'] == 'free_service') 'resetsAt': DateTime.utc(month.year, month.month + 1).toIso8601String(),
                        if (a['resetsAt'] != null && a['key'] != 'free_service')
                          'resetsAt': DateTime.utc(now.year, now.month, now.day + 1).toIso8601String(),
                      },
                  ]
                : [
                    for (final a in (p['allowances'] as List).cast<Map<String, dynamic>>())
                      if (a['key'] == 'free_service') {...a, 'used': money(a['used']), 'resetsAt': null},
                  ],
            'daily': daily(p['daily'] as List),
          };
        }(),
    ];
    final total = seed['total'] as Map<String, dynamic>;
    final budgetSum = budgets.values.fold(0, (a, b) => a + b);
    final budget = budgetSum == 0 ? null : budgetSum;
    final amount = money(total['amount']);
    return {
      ...seed,
      'month': key,
      'daysInMonth': days,
      'today': today,
      'elapsedDays': running ? (seed['elapsedDays'] as num) * now.day / seedToday : days,
      'total': {
        ...total,
        'amount': amount,
        'budget': budget,
        'forecast': running ? total['forecast'] : amount,
        'budgetState': running && budget != null && total['budgetState'] != 'none' ? total['budgetState'] : state(amount, budget),
        'previousToDate': running ? total['previousToDate'] : null,
      },
      'providers': providers,
      // The seed's rate stands for the Bank of Israel's of the day; switched off, the saved one is used.
      'exchangeRate': s['usdRateAuto'] == true
          ? {...seed['exchangeRate'] as Map<String, dynamic>, 'date': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}'}
          : {'value': s['usdRate'], 'source': 'manual', 'date': null},
      'settings': s,
    };
  }
}

class CostsMockProblem implements Exception {
  const CostsMockProblem(this.file);

  /// The `errors/<file>.json` problem body to answer with.
  final String file;
}
