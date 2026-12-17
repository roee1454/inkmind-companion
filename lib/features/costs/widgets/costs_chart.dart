import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import 'cost_card_parts.dart';

/// The month day by day, for the card in front: all services stacked on the summary, one service on its own card, and
/// for Groq the seconds of audio (it has no price to chart on the free plan).
class CostsChartCard extends StatelessWidget {
  const CostsChartCard({super.key, required this.month, required this.index, this.chartHeight = 168});

  final CostsMonth month;

  /// Taller beside the summary on a wide screen, so the two cards end together.
  final double chartHeight;

  /// 0 is the summary, then the providers in order.
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = month;
    final provider = index == 0 ? null : m.providers[index - 1];
    final (title, subtitle, chart) = provider == null ? _all(context) : _one(context, provider);
    return CostCardFrame(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
            Text(subtitle, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          ],
        ),
        chart ?? Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.xl),
          child: Text('אין נתונים יומיים להציג.', textAlign: TextAlign.center, style: AppText.bodySmall.copyWith(color: c.textTertiary)),
        ),
      ],
    );
  }

  /// Whole shekels, with one decimal for small amounts so a scale of 0 to 5 does not read 0, 3, 5.
  String _money(double v) {
    final rounded = (v * 10).round() / 10;
    if (rounded >= 10 || rounded == rounded.roundToDouble()) return money(rounded, currency: month.currency);
    return '${rounded.toStringAsFixed(1)} ${currencySymbol(month.currency)}';
  }

  double? _pace(double amount) => month.running && month.elapsedDays > 0 ? amount / month.elapsedDays : null;

  (String, String, Widget?) _all(BuildContext context) {
    final m = month;
    final billed = [for (final p in m.providers) if (p.provider != CostProvider.groq && p.hasFigures) p];
    if (billed.isEmpty) return ('לפי יום', 'כל השירותים, ב${currencySymbol(m.currency)}', null);
    final days = billed.first.daily.length;
    final values = [
      for (var i = 0; i < days; i++) [for (final p in billed) i < p.daily.length ? p.daily[i].amount : 0.0],
    ];
    final budget = m.total.budget;
    final perDay = budget == null ? null : budget / m.daysInMonth;
    return (
      'לפי יום',
      'Claude ו-WhatsApp, ב${currencySymbol(m.currency)}${m.running ? '. הימים הבאים לפי הקצב עד היום' : ''}',
      DailyBarsChart(
        height: chartHeight,
        daysInMonth: m.daysInMonth,
        values: values,
        series: [for (final p in billed) ChartSeries(providerName(p.provider), providerColor(context, p.provider))],
        today: m.today,
        forecastPerDay: _pace(m.total.amount.toDouble()),
        budgetPerDay: perDay,
        budgetLabel: perDay == null ? null : 'תקציב יומי ${_money(perDay)}',
        formatValue: _money,
        dayLabel: (d) => dayOfMonth(m.month, d),
        semanticsLabel: 'עלות יומית של ${periodTitle(m)}: סך ${_money(m.total.amount.toDouble())}',
      ),
    );
  }

  (String, String, Widget?) _one(BuildContext context, ProviderCost p) {
    final m = month;
    final name = providerName(p.provider);
    if (!p.hasFigures || p.daily.isEmpty) return ('לפי יום', name, null);
    if (p.provider == CostProvider.groq) {
      final day = p.allowances.where((a) => a.key == 'audio_day').firstOrNull;
      return (
        'לפי יום',
        'שניות אודיו שתומללו',
        DailyBarsChart(
          height: chartHeight,
          daysInMonth: m.daysInMonth,
          values: [for (final d in p.daily) [d.volume.toDouble()]],
          series: [ChartSeries(name, providerColor(context, CostProvider.claude))],
          today: m.today,
          budgetPerDay: day?.limit.toDouble(),
          budgetLabel: day == null ? null : 'מגבלה יומית ${secondsLabel(day.limit)}',
          formatValue: secondsLabel,
          dayLabel: (d) => dayOfMonth(m.month, d),
          semanticsLabel: 'שניות אודיו לפי יום ב${monthLabel(m.month)}',
        ),
      );
    }
    final perDay = p.budget == null ? null : p.budget! / m.daysInMonth;
    return (
      'לפי יום',
      '$name, ב${currencySymbol(m.currency)}',
      DailyBarsChart(
        height: chartHeight,
        daysInMonth: m.daysInMonth,
        values: [for (final d in p.daily) [d.amount]],
        series: [ChartSeries(name, providerColor(context, p.provider))],
        today: m.today,
        forecastPerDay: _pace(p.amount.toDouble()),
        budgetPerDay: perDay,
        budgetLabel: perDay == null ? null : 'תקציב יומי ${_money(perDay)}',
        formatValue: _money,
        dayLabel: (d) => dayOfMonth(m.month, d),
        semanticsLabel: 'עלות יומית של $name ב${monthLabel(m.month)}: סך ${_money(p.amount.toDouble())}',
      ),
    );
  }
}
