import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/cost_models.dart';
import '../logic/costs_format.dart';

/// The colours of money against a budget, on a computer: what was spent, what is still expected (one step lighter), and
/// both again in red for what lies past the budget.
abstract final class BudgetColors {
  static Color spent(BuildContext context) => context.colors.actionPrimary;
  static Color expected(BuildContext context) => Color.lerp(context.colors.borderStrong, context.colors.borderFocus, 0.65)!;
  static Color spentOver(BuildContext context) => context.colors.textDanger;
  static Color expectedOver(BuildContext context) => Color.lerp(context.colors.bgSurface, context.colors.textDanger, 0.68)!;
}

/// What was spent against a budget, as one bar from the start edge: up to the budget in the brand's colour, past it in red.
/// [forecast] goes on from there, lighter, to where the month is heading. The whole bar is the largest of the three.
class BudgetBar extends StatelessWidget {
  const BudgetBar({super.key, required this.spent, required this.budget, this.forecast = 0, this.height = 8, required this.label});

  final int spent;
  final int budget;
  final int forecast;
  final double height;

  /// What a screen reader says instead of the drawing.
  final String label;

  static int scaleOf(int spent, int budget, int forecast) => [spent, budget, forecast].reduce(math.max);

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _BudgetPainter(
          whole: scaleOf(spent, budget, forecast),
          parts: [
            (0, math.min(spent, budget), BudgetColors.spent(context)),
            (budget, spent, BudgetColors.spentOver(context)),
            (spent, math.min(forecast, budget), BudgetColors.expected(context)),
            (math.max(spent, budget), forecast, BudgetColors.expectedOver(context)),
          ],
          track: context.colors.bgSubtle,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    ),
  );
}

class _BudgetPainter extends CustomPainter {
  _BudgetPainter({required this.whole, required this.parts, required this.track, required this.rtl});

  final int whole;
  final List<(int from, int to, Color color)> parts;
  final Color track;
  final bool rtl;

  /// Between two parts, so they read as parts.
  static const _cut = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(math.min(5, size.height / 2))));
    canvas.drawRect(Offset.zero & size, Paint()..color = track);
    if (whole <= 0) return;
    for (final (from, to, color) in parts) {
      if (to <= from) continue;
      final start = from / whole * size.width;
      // However small, a part that is there can be seen.
      final end = math.max(to / whole * size.width - (to < whole ? _cut : 0), start + 1);
      canvas.drawRect(rtl ? Rect.fromLTRB(size.width - end, 0, size.width - start, size.height) : Rect.fromLTRB(start, 0, end, size.height), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_BudgetPainter old) => old.whole != whole || old.track != track || old.rtl != rtl || !_same(old.parts, parts);

  static bool _same(List<(int, int, Color)> a, List<(int, int, Color)> b) => Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
}

/// The month's bar at the top of the page: the budget as a mark with its amount above it, and under it what the colours in
/// the bar mean.
class MonthBar extends StatelessWidget {
  const MonthBar({super.key, required this.month});

  final CostsMonth month;

  static const double _height = 14;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final m = month;
    final spent = m.total.amount;
    final budget = m.total.budget!;
    final forecast = m.running ? m.total.forecast : 0;
    final at = budget / BudgetBar.scaleOf(spent, budget, forecast);
    String cash(int v) => money(v, currency: m.currency);
    final expected = forecast > spent;
    final expectedOver = forecast > math.max(spent, budget);
    Widget swatch(Color color) => Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: Radii.circular(3)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Grows from the mark back over what was spent, or forward when there is no room for it there.
        ExcludeSemantics(
          child: SizedBox(
            height: 22,
            child: CustomSingleChildLayout(
              delegate: _OverMark(at, rtl: Directionality.of(context) == TextDirection.rtl),
              child: Text('תקציב ${cash(budget)}', maxLines: 1, style: AppText.labelMedium.copyWith(fontSize: 13, height: 18 / 13, color: c.textPrimary)),
            ),
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            BudgetBar(
              spent: spent,
              budget: budget,
              forecast: forecast,
              height: _height,
              label: '${cash(spent)} מתוך תקציב של ${cash(budget)}${m.running ? ', צפי לסוף החודש ${cash(forecast)}' : ''}',
            ),
            Positioned.fill(
              top: -4,
              bottom: -4,
              child: Align(
                alignment: AlignmentDirectional(at * 2 - 1, 0),
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(color: c.textPrimary, border: Border.symmetric(vertical: BorderSide(color: c.bgSurface))),
                ),
              ),
            ),
          ],
        ),
        if (forecast > 0 || spent > budget)
          Padding(
            padding: const EdgeInsets.only(top: Space.md),
            child: ExcludeSemantics(
              child: Wrap(
                spacing: 18,
                runSpacing: Space.xs,
                children: [
                  ChartKey(color: BudgetColors.spent(context), label: m.running ? 'עד עכשיו' : 'בסך הכול'),
                  if (expected) ChartKey(color: BudgetColors.expected(context), label: 'צפי לסוף החודש'),
                  if (spent > budget && expectedOver)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Space.xs,
                      children: [swatch(BudgetColors.spentOver(context)), ChartKey(color: BudgetColors.expectedOver(context), label: 'מעל התקציב')],
                    )
                  else if (spent > budget || expectedOver)
                    ChartKey(color: spent > budget ? BudgetColors.spentOver(context) : BudgetColors.expectedOver(context), label: 'מעל התקציב'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Puts a label over the mark that stands at [at] of the width, on the side that has room for it.
class _OverMark extends SingleChildLayoutDelegate {
  const _OverMark(this.at, {required this.rtl});

  final double at;
  final bool rtl;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final mark = size.width * at;
    final double start = (at > 0.35 ? mark - child.width : mark).clamp(0.0, math.max(0.0, size.width - child.width));
    return Offset(rtl ? size.width - start - child.width : start, 0);
  }

  @override
  bool shouldRelayout(_OverMark old) => old.at != at || old.rtl != rtl;
}
