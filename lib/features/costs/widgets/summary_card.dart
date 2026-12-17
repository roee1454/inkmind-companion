import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import 'cost_card_parts.dart';

/// The month in one card: the total, the total against the budgets, each service's share, and what needs a look.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.month, required this.now, required this.onOpen, required this.onSetBudget});

  final CostsMonth month;
  final DateTime now;

  /// Opens a service's card.
  final ValueChanged<CostProvider> onOpen;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = month;
    final badge = budgetBadge(m.total.budgetState, total: true);
    final trend = trendLine(m);
    final needs = [
      for (final p in m.providers)
        if (attentionOf(p) != null) p,
    ];
    return CostCardFrame(
      children: [
        Row(
          children: [
            Expanded(child: Text(periodTitle(m), style: AppText.titleSmall.copyWith(color: c.textPrimary))),
            if (badge != null) StatusBadge(label: badge.$1, tone: badge.$2 ? StatusTone.danger : StatusTone.warning),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.xs,
          children: [
            AmountDisplay(m.total.amount, symbol: currencySymbol(m.currency)),
            if (trend != null)
              Row(
                spacing: Space.xs,
                children: [
                  Icon(m.total.amount >= (m.total.previousToDate ?? 0) ? AppIcons.trendUp : AppIcons.trendDown, size: 16, color: c.textSecondary),
                  Flexible(child: Text(trend, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
                ],
              ),
          ],
        ),
        _budget(context),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final p in m.providers) _ProviderRow(provider: p, now: now, onTap: () => onOpen(p.provider), currency: m.currency)],
        ),
        if (needs.isNotEmpty)
          AttentionStrip(
            title: needs.length == 1 ? 'דבר אחד דורש תשומת לב' : '${needs.length} דורשים תשומת לב',
            subtitle: needs.map(attentionOf).join(' · '),
            marks: [for (final p in needs) (AppIcons.alertCircle, attentionIsDanger(p) ? MarkTone.danger : MarkTone.warning)],
            onTap: () => onOpen(needs.first.provider),
          ),
      ],
    );
  }

  Widget _budget(BuildContext context) {
    final c = context.colors;
    final m = month;
    final budget = m.total.budget;
    if (budget == null) {
      return Row(
        children: [
          Expanded(child: Text('אין תקציב חודשי. עם תקציב יופיעו כאן קצב והתראה לפני חריגה.', style: AppText.bodySmall.copyWith(color: c.textSecondary))),
          const SizedBox(width: Space.sm),
          AppButton(label: 'הגדרת תקציב', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: onSetBudget),
        ],
      );
    }
    final over = m.total.forecast - budget;
    return UsageMeter(
      label: 'החודש מול התקציב',
      valueText: '${formatAmount(m.total.amount)} מתוך ${money(budget, currency: m.currency)}',
      used: m.total.amount.toDouble(),
      max: budget.toDouble(),
      forecast: m.running ? m.total.forecast.toDouble() : null,
      mark: budget.toDouble(),
      segments: [for (final p in m.providers) UsageSegment(p.amount.toDouble(), providerColor(context, p.provider))],
      tone: usageToneOf(m.total.budgetState),
      caption: m.running ? 'יום ${m.today} מתוך ${m.daysInMonth}' : null,
      captionEnd: m.running
          ? 'תחזית ${money(m.total.forecast, currency: m.currency)}${over > 0 ? ', ${money(over, currency: m.currency)} מעל' : ''}'
          : null,
    );
  }
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({required this.provider, required this.now, required this.onTap, required this.currency});

  final ProviderCost provider;
  final DateTime now;
  final VoidCallback onTap;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = provider;
    final tone = providerTone(p);
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.md,
      semanticLabel: '${providerName(p.provider)}, ${money(p.amount, currency: currency)}',
      builder: (_, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: providerColor(context, p.provider), borderRadius: Radii.circular(3))),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Text(providerName(p.provider), style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                      if (tone != null) TabToneDot(tone),
                    ],
                  ),
                  Text(providerStatusLine(p, now), style: AppText.caption.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
            if (p.hasFigures) AmountDisplay(p.amount, size: AmountSize.small, symbol: currencySymbol(currency)),
            const SizedBox(width: Space.xs),
            Icon(AppIcons.forward, size: 20, color: c.iconSecondary),
          ],
        ),
      ),
    );
  }
}
