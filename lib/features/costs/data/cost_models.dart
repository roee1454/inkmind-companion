import 'package:inkmind_api/inkmind_api.dart';

/// The three providers the costs page shows, in its order. [google] is the bot: what its language models cost.
enum CostProvider { google, whatsapp, groq }

/// `pending`: never fetched yet. `failed`: the last fetch failed; what was fetched before is still shown.
enum ProviderStatus { ok, notConfigured, pending, failed }

enum BudgetState { none, ok, warn, over }

enum AllowanceState { ok, warn, over }

enum AllowanceUnit { messages, seconds, requests }

class CostLine {
  const CostLine({required this.key, required this.label, this.detail, this.amount});

  final String key;
  final String label;
  final String? detail;

  /// Null when nothing of the kind was sent this month.
  final int? amount;
}

/// A limit the usage runs against: free WhatsApp service messages, Groq's free plan.
class CostAllowance {
  const CostAllowance({
    required this.key,
    required this.label,
    required this.used,
    required this.limit,
    required this.unit,
    required this.state,
    this.resetsAt,
  });

  final String key;
  final String label;
  final int used;
  final int limit;
  final AllowanceUnit unit;
  final AllowanceState state;

  /// When the count starts again; null for a window that rolls (the last hour).
  final DateTime? resetsAt;
}

class DailyCost {
  const DailyCost({required this.day, required this.amount, required this.volume});

  final int day;

  /// In the studio currency, to the agora.
  final double amount;

  /// Audio seconds for Groq, messages for WhatsApp, calls to the model for the bot.
  final int volume;
}

class ProviderCost {
  const ProviderCost({
    required this.provider,
    required this.status,
    required this.estimated,
    required this.amount,
    required this.forecast,
    required this.budgetState,
    this.syncedAt,
    this.errorCode,
    this.errorMessage,
    this.budget,
    this.overSince,
    this.projectedOverOn,
    this.lines = const [],
    this.allowances = const [],
    this.daily = const [],
  });

  final CostProvider provider;
  final ProviderStatus status;
  final bool estimated;
  final DateTime? syncedAt;

  /// `unauthorized`, `failed` or `currency`.
  final String? errorCode;
  final String? errorMessage;
  final int amount;
  final int? budget;
  final int forecast;
  final BudgetState budgetState;
  final DateTime? overSince;
  final DateTime? projectedOverOn;
  final List<CostLine> lines;
  final List<CostAllowance> allowances;
  final List<DailyCost> daily;

  /// Whether there are figures to show (fetched now or before).
  bool get hasFigures => status == ProviderStatus.ok || (status == ProviderStatus.failed && syncedAt != null);
}

class CostSettings {
  const CostSettings({
    required this.botBudget,
    required this.whatsappBudget,
    required this.usdRate,
    required this.usdRateAuto,
    required this.groqPaidPlan,
  });

  final int botBudget;
  final int whatsappBudget;

  /// The saved rate: the one used when [usdRateAuto] is off, or no public source answers.
  final double usdRate;

  /// Take the rate of the day from the Bank of Israel.
  final bool usdRateAuto;
  final bool groqPaidPlan;
}

/// Where the page's dollar rate came from.
enum RateSource { boi, ecb, manual }

/// The dollar rate behind every converted figure on the page.
class ExchangeRate {
  const ExchangeRate({required this.value, required this.source, this.date});

  /// Studio currency per US dollar.
  final double value;
  final RateSource source;

  /// The day the source published it; null for the saved rate.
  final DateTime? date;
}

class CostsTotal {
  const CostsTotal({required this.amount, required this.forecast, required this.budgetState, this.budget, this.previousToDate});

  final int amount;
  final int? budget;
  final int forecast;
  final BudgetState budgetState;

  /// The previous month up to the same day, while this one runs.
  final int? previousToDate;
}

class CostsMonth {
  const CostsMonth({
    required this.month,
    required this.currency,
    required this.daysInMonth,
    required this.elapsedDays,
    required this.total,
    required this.providers,
    required this.settings,
    this.today,
    this.exchangeRate,
  });

  /// `YYYY-MM`.
  final String month;
  final String currency;
  final int daysInMonth;

  /// Today's day of the month while it runs, else null.
  final int? today;
  final double elapsedDays;
  final CostsTotal total;
  final List<ProviderCost> providers;
  final CostSettings settings;

  /// Null when the studio counts in dollars.
  final ExchangeRate? exchangeRate;

  ProviderCost of(CostProvider p) => providers.firstWhere((x) => x.provider == p);

  bool get running => today != null;

  factory CostsMonth.fromDto(CostsMonthDtoOutput d) => CostsMonth(
    month: d.month,
    currency: d.currency,
    daysInMonth: d.daysInMonth,
    today: d.today,
    elapsedDays: d.elapsedDays.toDouble(),
    total: CostsTotal(
      amount: d.total.amount,
      budget: d.total.budget,
      forecast: d.total.forecast,
      budgetState: _budgetState(d.total.budgetState.value),
      previousToDate: d.total.previousToDate,
    ),
    providers: [for (final p in d.providers) _provider(p)],
    exchangeRate: d.exchangeRate == null
        ? null
        : ExchangeRate(
            value: d.exchangeRate!.value.toDouble(),
            source: switch (d.exchangeRate!.source_.value) {
              'boi' => RateSource.boi,
              'ecb' => RateSource.ecb,
              _ => RateSource.manual,
            },
            date: d.exchangeRate!.date,
          ),
    settings: CostSettings(
      botBudget: d.settings.botBudget,
      whatsappBudget: d.settings.whatsappBudget,
      usdRate: d.settings.usdRate.toDouble(),
      usdRateAuto: d.settings.usdRateAuto,
      groqPaidPlan: d.settings.groqPaidPlan,
    ),
  );
}

CostSettings costSettingsFromDto(CostSettingsDtoOutput d) => CostSettings(
  botBudget: d.botBudget,
  whatsappBudget: d.whatsappBudget,
  usdRate: d.usdRate.toDouble(),
  usdRateAuto: d.usdRateAuto,
  groqPaidPlan: d.groqPaidPlan,
);

BudgetState _budgetState(String v) => switch (v) {
  'ok' => BudgetState.ok,
  'warn' => BudgetState.warn,
  'over' => BudgetState.over,
  _ => BudgetState.none,
};

AllowanceState _allowanceState(String v) => switch (v) {
  'warn' => AllowanceState.warn,
  'over' => AllowanceState.over,
  _ => AllowanceState.ok,
};

ProviderCost _provider(CostsMonthDtoOutputProvidersInner p) => ProviderCost(
  provider: switch (p.provider.value) {
    'whatsapp' => CostProvider.whatsapp,
    'groq' => CostProvider.groq,
    _ => CostProvider.google,
  },
  status: switch (p.status.value) {
    'ok' => ProviderStatus.ok,
    'not_configured' => ProviderStatus.notConfigured,
    'pending' => ProviderStatus.pending,
    _ => ProviderStatus.failed,
  },
  estimated: p.estimated,
  syncedAt: p.syncedAt,
  errorCode: p.error?.code.value,
  errorMessage: p.error?.message,
  amount: p.amount,
  budget: p.budget,
  forecast: p.forecast,
  budgetState: _budgetState(p.budgetState.value),
  overSince: p.overSince,
  projectedOverOn: p.projectedOverOn,
  lines: [for (final l in p.lines) CostLine(key: l.key, label: l.label, detail: l.detail, amount: l.amount)],
  allowances: [
    for (final a in p.allowances)
      CostAllowance(
        key: a.key,
        label: a.label,
        used: a.used,
        limit: a.limit,
        unit: switch (a.unit.value) {
          'seconds' => AllowanceUnit.seconds,
          'requests' => AllowanceUnit.requests,
          _ => AllowanceUnit.messages,
        },
        state: _allowanceState(a.state.value),
        resetsAt: a.resetsAt,
      ),
  ],
  daily: [for (final d in p.daily) DailyCost(day: d.day, amount: d.amount.toDouble(), volume: d.volume)],
);
