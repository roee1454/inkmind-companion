import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/motion/scrubbable_nav_wrapper.dart';
import '../../../ui/ui.dart';
import '../data/payment_models.dart';
import '../logic/payment_format.dart';

/// The two totals at the head of the list on a computer: what customers owe and which deposits are missing. They are also
/// the switch between the two lists, so both sums are always in sight. Without an [overview] the sums are still loading.
class TotalsSwitch extends StatelessWidget {
  const TotalsSwitch({super.key, required this.overview, required this.tab, required this.onChanged});

  final PaymentsOverview? overview;

  /// 0 for debts, 1 for missing deposits.
  final int tab;
  final ValueChanged<int> onChanged;

  static const double _pad = Space.xs;

  static String _count(int n, {required String none, required String one, required String many}) => switch (n) {
    0 => none,
    1 => one,
    _ => '$n $many',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final o = overview;
    // Three lines of text, which grow with the reader's own text size.
    final height = MediaQuery.textScalerOf(context).scale(66) + 16;
    final halves = [
      ('חובות', o?.totalDue, o == null ? '' : _count(o.debts.length, none: 'אין חובות', one: 'פרויקט אחד', many: 'פרויקטים')),
      ('מקדמות שלא שולמו', o?.totalDeposits, o == null ? '' : _count(o.deposits.length, none: 'הכול שולם', one: 'תור אחד', many: 'תורים')),
    ];
    return Container(
      height: height + _pad * 2,
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.card)),
      child: ScrubbableNavWrapper(
        itemCount: halves.length,
        selectedIndex: tab,
        onSelected: onChanged,
        padding: const EdgeInsets.all(_pad),
        indicatorHeight: height,
        indicatorTop: 0,
        indicator: DecoratedBox(decoration: BoxDecoration(color: c.actionPrimary, borderRadius: Radii.circular(Radii.lg))),
        builder: (context, current) => Row(
          children: [
            for (final (i, (label, sum, caption)) in halves.indexed)
              Expanded(
                child: _Half(label: label, sum: sum, caption: caption, height: height, selected: i == current, onTap: () => onChanged(i)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Half extends StatelessWidget {
  const _Half({required this.label, required this.sum, required this.caption, required this.height, required this.selected, required this.onTap});

  final String label;
  final int? sum;
  final String caption;
  final double height;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final quiet = selected ? c.textOnPrimary : c.textSecondary;
    final sum = this.sum;
    // In the narrowest list a long line shrinks: half a sum of money is a wrong one.
    Widget line(String text, TextStyle style) => FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(text, maxLines: 1, style: style));
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.lg,
        motion: PressMotion.none,
        semanticLabel: sum == null ? label : '$label, ${sumText(sum)}, $caption',
        builder: (_, _) => Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line(label, AppText.labelMedium.copyWith(color: quiet)),
              if (sum == null) ...[
                const SizedBox(height: Space.sm),
                // The ink of a skeleton does not show on the filled half: there it is a pale bar.
                selected
                    ? Container(width: 84, height: 22, decoration: BoxDecoration(color: c.textOnPrimary.withValues(alpha: 0.3), borderRadius: Radii.circular(7)))
                    : const AppSkeleton(width: 84, height: 22),
              ] else ...[
                line(sumText(sum), AppText.titleMedium.copyWith(fontSize: 22, height: 28 / 22, color: selected ? c.textOnPrimary : c.textPrimary)),
                line(caption, AppText.caption.copyWith(color: quiet)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
