import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/costs_format.dart';

/// The surface the page's panels sit on.
class CostCardFrame extends StatelessWidget {
  const CostCardFrame({super.key, required this.children, this.gap = Space.lg, this.padding = const EdgeInsets.all(Space.lg)});

  final List<Widget> children;
  final double gap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // On a phone the parts stand on the page itself.
    if (context.onPhone) {
      return Padding(
        padding: padding.resolve(Directionality.of(context)).copyWith(left: 0, right: 0),
        child: FlushRows(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: gap, children: children)),
      );
    }
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: context.onPhone ? phoneCard(context) : BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: gap, children: children),
    );
  }
}

/// One part of a bill: what it is, a quiet second line, and what it cost, or [nothing] in words when that rounds to 0.
class CostLineRow extends StatelessWidget {
  const CostLineRow({super.key, required this.label, this.detail, required this.amount, this.nothing, required this.currency});

  final String label;
  final String? detail;
  final int amount;
  final (String, CostTone)? nothing;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final none = nothing;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                if (detail != null) Text(detail!, style: context.meta.copyWith(color: c.textTertiary)),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          none != null
              ? Text(none.$1, style: AppText.labelLarge.copyWith(color: toneColor(context, none.$2)))
              : AmountDisplay(amount, size: AmountSize.small, symbol: currencySymbol(currency)),
        ],
      ),
    );
  }
}

Color toneColor(BuildContext context, CostTone tone) => switch (tone) {
  CostTone.quiet => context.colors.textTertiary,
  CostTone.ok => context.colors.textSuccess,
  CostTone.warn => DataColors.caption(context, UsageTone.warn),
  CostTone.over => context.colors.textDanger,
};
