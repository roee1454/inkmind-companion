import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';

/// One series of a chart: its name in the legend and its colour (from [DataColors.series], in order).
class ChartSeries {
  const ChartSeries(this.label, this.color);

  final String label;
  final Color color;
}

/// A month as one bar a day, stacked by series. Day 1 sits at the start (the right in Hebrew) and the scale at the end.
///
/// [values] holds the days that have begun, each with one value per series. The days after [today] are drawn as hollow
/// bars at [forecastPerDay], so the rest of the month reads as an estimate; today's bar is lighter, since the day is not
/// over. [budgetPerDay] draws a dashed line. Tapping or hovering a bar shows its figures in the line above the chart,
/// where the legend is the rest of the time.
class DailyBarsChart extends StatefulWidget {
  const DailyBarsChart({
    super.key,
    required this.daysInMonth,
    required this.values,
    required this.series,
    required this.formatValue,
    required this.dayLabel,
    required this.semanticsLabel,
    this.today,
    this.forecastPerDay,
    this.budgetPerDay,
    this.budgetLabel,
    this.height = 168,
  });

  final int daysInMonth;
  final List<List<double>> values;
  final List<ChartSeries> series;
  final String Function(double value) formatValue;

  /// "17 בדצמבר" for day 17: the readout's heading.
  final String Function(int day) dayLabel;

  /// What a screen reader says for the whole chart.
  final String semanticsLabel;
  final int? today;
  final double? forecastPerDay;
  final double? budgetPerDay;

  /// The legend entry of the budget line ("תקציב יומי 19 ₪").
  final String? budgetLabel;
  final double height;

  @override
  State<DailyBarsChart> createState() => _DailyBarsChartState();
}

class _DailyBarsChartState extends State<DailyBarsChart> {
  int? _selected;

  static const _axis = 36.0;

  int? _dayAt(Offset p, double width) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final plot = width - _axis;
    final x = rtl ? width - p.dx : p.dx;
    if (x < 0 || x > plot) return null;
    final day = (x / (plot / widget.daysInMonth)).floor() + 1;
    return day >= 1 && day <= widget.values.length ? day : null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = _selected;
    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ExcludeSemantics(child: selected == null ? _legend(c) : _readout(c, selected)),
            ),
          ),
          SizedBox(
            height: widget.height,
            child: LayoutBuilder(
              builder: (context, box) => MouseRegion(
                onHover: (e) => setState(() => _selected = _dayAt(e.localPosition, box.maxWidth)),
                onExit: (_) => setState(() => _selected = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) {
                    final day = _dayAt(d.localPosition, box.maxWidth);
                    setState(() => _selected = day == _selected ? null : day);
                  },
                  child: CustomPaint(
                    size: Size(box.maxWidth, widget.height),
                    painter: _BarsPainter(
                      daysInMonth: widget.daysInMonth,
                      values: widget.values,
                      colors: [for (final s in widget.series) s.color],
                      today: widget.today,
                      forecast: widget.forecastPerDay,
                      budget: widget.budgetPerDay,
                      selected: selected,
                      rtl: Directionality.of(context) == TextDirection.rtl,
                      grid: c.borderDefault,
                      ghost: c.borderStrong,
                      highlight: c.bgSubtle,
                      budgetColor: c.textSecondary,
                      label: context.meta.copyWith(color: c.textTertiary),
                      todayLabel: AppText.labelSmall.copyWith(color: c.textSecondary),
                      formatValue: widget.formatValue,
                      axis: _axis,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(AppColors c) => Wrap(
    spacing: Space.md,
    runSpacing: Space.xxs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (widget.series.length > 1)
        for (final s in widget.series) ChartKey(color: s.color, label: s.label),
      if (widget.budgetLabel != null) ChartKey(color: c.textSecondary, label: widget.budgetLabel!, dashed: true),
    ],
  );

  Widget _readout(AppColors c, int day) {
    final values = widget.values[day - 1];
    final total = values.fold<double>(0, (a, b) => a + b);
    return Wrap(
      spacing: Space.md,
      runSpacing: Space.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${widget.dayLabel(day)}${day == widget.today ? ' (עד עכשיו)' : ''}: ${widget.formatValue(total)}',
          style: AppText.labelMedium.copyWith(color: c.textPrimary),
        ),
        if (widget.series.length > 1)
          for (var i = 0; i < widget.series.length; i++)
            ChartKey(color: widget.series[i].color, label: '${widget.series[i].label} ${widget.formatValue(values[i])}'),
      ],
    );
  }
}

/// One entry of a chart's legend: a swatch in the series colour and its name. [dashed] is the key of a line.
class ChartKey extends StatelessWidget {
  const ChartKey({super.key, required this.color, required this.label, this.dashed = false});

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dashed
            ? SizedBox(
                width: 14,
                height: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [for (var i = 0; i < 3; i++) Container(width: 3, height: 2, color: color)],
                ),
              )
            : Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: Radii.circular(3))),
        const SizedBox(width: Space.xs),
        Text(label, style: context.meta.copyWith(color: c.textSecondary)),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.daysInMonth,
    required this.values,
    required this.colors,
    required this.today,
    required this.forecast,
    required this.budget,
    required this.selected,
    required this.rtl,
    required this.grid,
    required this.ghost,
    required this.highlight,
    required this.budgetColor,
    required this.label,
    required this.todayLabel,
    required this.formatValue,
    required this.axis,
  });

  final int daysInMonth;
  final List<List<double>> values;
  final List<Color> colors;
  final int? today;
  final double? forecast;
  final double? budget;
  final int? selected;
  final bool rtl;
  final Color grid;
  final Color ghost;
  final Color highlight;
  final Color budgetColor;
  final TextStyle label;
  final TextStyle todayLabel;
  final String Function(double) formatValue;
  final double axis;

  static const _bottom = 20.0;

  /// A round top for the scale: 1, 2 or 5 times a power of ten, so the middle line is round too.
  static double _nice(double v) {
    if (v <= 0) return 1;
    final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final m in [1.0, 2.0, 5.0, 10.0]) {
      if (v <= m * p) return m * p;
    }
    return 10 * p;
  }

  void _text(Canvas canvas, String s, TextStyle style, Offset at, {double alignX = 0.5}) {
    final tp = TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.rtl)..layout();
    tp.paint(canvas, at - Offset(tp.width * alignX, 0));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = size.width - axis;
    final plotH = size.height - _bottom;
    final totals = [for (final d in values) d.fold<double>(0, (a, b) => a + b)];
    final top = _nice([...totals, forecast ?? 0, budget ?? 0, 0.0].reduce(math.max) * 1.05);
    double y(double v) => plotH - (v / top) * plotH;
    final slot = plotW / daysInMonth;
    final barW = math.max(slot * 0.62, 2.0);
    // Day 1 at the start edge (the right in Hebrew); the scale sits past the end edge.
    final plotLeft = rtl ? axis : 0.0;
    double left(int day) {
      final fromStart = (day - 1) * slot + (slot - barW) / 2;
      return rtl ? plotLeft + plotW - fromStart - barW : fromStart;
    }

    final labelX = rtl ? axis / 2 : size.width - axis / 2;
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final gy = y(top * f);
      canvas.drawLine(Offset(plotLeft, gy), Offset(plotLeft + plotW, gy), gridPaint);
      _text(canvas, formatValue(top * f), label, Offset(labelX, gy - 8));
    }

    final sel = selected;
    if (sel != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(left(sel) - (slot - barW) / 2, 0, slot, plotH), const Radius.circular(4)),
        Paint()..color = highlight,
      );
    }

    final f = forecast;
    final last = today ?? daysInMonth;
    if (f != null && f > 0) {
      final stroke = Paint()
        ..color = ghost
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      for (var day = last + 1; day <= daysInMonth; day++) {
        final r = RRect.fromRectAndCorners(
          Rect.fromLTRB(left(day) + 0.5, y(f), left(day) + barW - 0.5, plotH),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        );
        canvas.drawRRect(r, stroke);
      }
    }

    for (var i = 0; i < values.length; i++) {
      final day = i + 1;
      final dim = day == today ? 0.55 : 1.0;
      var base = 0.0;
      final parts = values[i];
      for (var s = 0; s < parts.length; s++) {
        final v = parts[s];
        if (v <= 0) continue;
        final isTop = parts.skip(s + 1).every((x) => x <= 0);
        final rect = Rect.fromLTRB(left(day), y(base + v), left(day) + barW, y(base) - (base > 0 ? 1.5 : 0));
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.circular(isTop ? 2 : 0),
            topRight: Radius.circular(isTop ? 2 : 0),
          ),
          Paint()..color = colors[s % colors.length].withValues(alpha: dim),
        );
        base += v;
      }
    }

    final b = budget;
    if (b != null && b > 0) {
      final by = y(b);
      final paint = Paint()
        ..color = budgetColor
        ..strokeWidth = 1.5;
      for (var x = plotLeft; x < plotLeft + plotW; x += 7) {
        canvas.drawLine(Offset(x, by), Offset(math.min(x + 4, plotLeft + plotW), by), paint);
      }
    }

    for (final day in {1, 8, 15, 22, 29}) {
      if (day > daysInMonth || (today != null && (day - today!).abs() < 3)) continue;
      _text(canvas, '$day', label, Offset(left(day) + barW / 2, plotH + 4));
    }
    if (today != null) _text(canvas, 'היום', todayLabel, Offset(left(today!) + barW / 2, plotH + 3));
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values ||
      old.selected != selected ||
      old.today != today ||
      old.forecast != forecast ||
      old.budget != budget ||
      old.rtl != rtl ||
      old.grid != grid;
}
