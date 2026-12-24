import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';
import 'cost_card_parts.dart';

/// The month at a glance: what it cost so far, against the budget, and one sentence on where it is heading.
class MonthSummary extends StatelessWidget {
  const MonthSummary({super.key, required this.month, required this.onSetBudget});

  final CostsMonth month;
  final VoidCallback onSetBudget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = month;
    final budget = m.total.budget;
    final status = monthStatus(m);
    return CostCardFrame(
      gap: Space.md,
      children: [
        Text(periodTitle(m), style: AppText.labelMedium.copyWith(color: c.textSecondary)),
        AmountDisplay(m.total.amount, symbol: currencySymbol(m.currency)),
        if (budget != null && budget > 0) ...[
          AppProgressBar(value: m.total.amount / budget, thick: true, tone: _barTone(m)),
          Row(
            mainAxisAlignment: context.onPhone ? MainAxisAlignment.end : MainAxisAlignment.spaceBetween,
            children: [
              if (!context.onPhone)
                Text(
                  m.running ? '${money(m.total.amount, currency: m.currency)} עד עכשיו' : '${money(m.total.amount, currency: m.currency)} בסך הכול',
                  style: context.meta.copyWith(color: c.textTertiary),
                ),
              Text('תקציב ${money(budget, currency: m.currency)}', style: context.meta.copyWith(color: c.textTertiary)),
            ],
          ),
        ],
        if (status != null) StatusSentence(text: status.$1, tone: status.$2),
        if (budget == null || budget <= 0)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(label: 'הגדרת תקציב', style: AppButtonStyle.tertiary, size: AppButtonSize.small, onPressed: onSetBudget),
          ),
      ],
    );
  }

  static ProgressTone _barTone(CostsMonth m) {
    final budget = m.total.budget!;
    if (m.total.amount > budget) return ProgressTone.danger;
    if (m.running && m.total.forecast > budget) return ProgressTone.warning;
    return ProgressTone.primary;
  }
}

/// A sentence with an icon that says how it stands: a check when in order, a warning sign when not.
class StatusSentence extends StatelessWidget {
  const StatusSentence({super.key, required this.text, required this.tone});

  final String text;
  final CostTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final (icon, color) = switch (tone) {
      CostTone.ok => (AppIcons.checkCircle, c.textSuccess),
      CostTone.warn => (AppIcons.alertCircle, desk ? c.textWarning : DataColors.usage(context, UsageTone.warn)),
      CostTone.over => (AppIcons.alertCircle, c.textDanger),
      CostTone.quiet => (AppIcons.info, c.iconSecondary),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.sm,
      children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: AppGlyphIcon(icon, size: desk ? 20 : 18, color: color)),
        Expanded(child: Text(text, style: (desk ? AppText.bodyMedium.copyWith(fontSize: 15) : context.under).copyWith(color: c.textPrimary))),
      ],
    );
  }
}
