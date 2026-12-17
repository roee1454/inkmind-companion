import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';

/// Claude's mark is one colour; it is drawn in Anthropic's coral, as Anthropic shows it.
const claudeCoral = Color(0xFFD97757);

/// The surface every card of the page sits on.
class CostCardFrame extends StatelessWidget {
  const CostCardFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: children),
    );
  }
}

/// The colour of a provider in the charts and the summary's split.
Color providerColor(BuildContext context, CostProvider p) {
  final series = DataColors.series(context);
  return switch (p) {
    CostProvider.claude => series[0],
    CostProvider.whatsapp => series[1],
    CostProvider.groq => context.colors.textTertiary,
  };
}

AllowanceState worstAllowance(ProviderCost p) => p.allowances.fold(
  AllowanceState.ok,
  (w, a) => a.state.index > w.index ? a.state : w,
);

/// The tone of a provider's tab dot: danger for a failed fetch or a passed ceiling, warning for one ahead.
StatusTone? providerTone(ProviderCost p) {
  if (attentionIsDanger(p)) return StatusTone.danger;
  if (p.budgetState == BudgetState.warn || worstAllowance(p) == AllowanceState.warn) return StatusTone.warning;
  return null;
}

UsageTone usageToneOf(BudgetState s) => switch (s) {
  BudgetState.over => UsageTone.over,
  BudgetState.warn => UsageTone.warn,
  _ => UsageTone.ok,
};

UsageTone allowanceTone(AllowanceState s) => switch (s) {
  AllowanceState.over => UsageTone.over,
  AllowanceState.warn => UsageTone.warn,
  AllowanceState.ok => UsageTone.ok,
};

/// The top of a service card: its logo, name and source, and the one badge that matters.
class ProviderHeader extends StatelessWidget {
  const ProviderHeader({super.key, required this.provider, required this.now});

  final ProviderCost provider;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = provider.provider;
    final synced = provider.syncedAt;
    final sub = p == CostProvider.groq || synced == null
        ? providerVendor(p)
        : '${providerVendor(p)} · ${provider.status == ProviderStatus.failed ? asOfLabel(synced, now) : syncedLabel(synced, now)}';
    final badge = _badge();
    return Row(
      children: [
        BrandTile(asset: providerAsset(p), label: providerName(p), tint: p == CostProvider.claude ? claudeCoral : null, size: 40),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(providerName(p), style: AppText.titleSmall.copyWith(color: c.textPrimary)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        ?badge,
      ],
    );
  }

  Widget? _badge() {
    final p = provider;
    if (p.status == ProviderStatus.notConfigured) return const StatusBadge(label: 'לא מחובר', dot: false);
    if (p.status == ProviderStatus.failed) return const StatusBadge(label: 'לא התעדכן', tone: StatusTone.danger);
    final b = budgetBadge(p.budgetState);
    if (b != null) return StatusBadge(label: b.$1, tone: b.$2 ? StatusTone.danger : StatusTone.warning);
    if (worstAllowance(p) == AllowanceState.over) return const StatusBadge(label: 'מעל המגבלה', tone: StatusTone.danger);
    if (p.estimated) return const StatusBadge(label: 'הערכה', dot: false);
    return null;
  }
}

/// One category of a card: what it is, a quiet second line, and what it cost.
class CostLineRow extends StatelessWidget {
  const CostLineRow({super.key, required this.line, required this.currency});

  final CostLine line;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final amount = line.amount;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(line.label, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                if (line.detail != null) Text(line.detail!, style: AppText.caption.copyWith(color: c.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          amount == null
              ? Text('לא נשלחו', style: AppText.bodySmall.copyWith(color: c.textTertiary))
              : AmountDisplay(amount, size: AmountSize.small, symbol: currencySymbol(currency)),
        ],
      ),
    );
  }
}

/// A card's amount, large, with what it covers beside it.
class CostAmount extends StatelessWidget {
  const CostAmount({super.key, required this.amount, required this.currency, required this.caption});

  final int amount;
  final String currency;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: Space.sm,
      children: [
        AmountDisplay(amount, symbol: currencySymbol(currency)),
        Flexible(child: Text(caption, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
      ],
    );
  }
}

/// The meter of an allowance (free messages, a free plan's limit).
class AllowanceMeter extends StatelessWidget {
  const AllowanceMeter({super.key, required this.allowance, required this.now});

  final CostAllowance allowance;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final a = allowance;
    return UsageMeter(
      label: a.label,
      valueText: allowanceValue(a),
      used: a.used.toDouble(),
      max: a.limit.toDouble(),
      mark: a.used > a.limit ? a.limit.toDouble() : null,
      tone: allowanceTone(a.state),
      caption: allowanceCaption(a),
      captionEnd: allowanceReset(a, now),
    );
  }
}

/// The meter of a budget, with the month's forecast while it runs.
class BudgetMeter extends StatelessWidget {
  const BudgetMeter({super.key, required this.provider, required this.running, required this.currency});

  final ProviderCost provider;
  final bool running;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final budget = p.budget!;
    return UsageMeter(
      label: 'תקציב חודשי',
      valueText: '${formatAmount(p.amount)} מתוך ${money(budget, currency: currency)}',
      used: p.amount.toDouble(),
      max: budget.toDouble(),
      forecast: running ? p.forecast.toDouble() : null,
      mark: budget.toDouble(),
      tone: usageToneOf(p.budgetState),
      caption: budgetCaption(p, currency: currency),
      captionEnd: budgetCaptionEnd(p, running: running, currency: currency),
    );
  }
}
