import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_chart.dart' show ChartKey;
import 'app_desk.dart';
import 'app_feedback.dart' show AppSkeleton;
import 'app_usage.dart' show DataColors;

/// One row of a ranked list of bars: what is counted and its number, and under them a bar as long as its share of the
/// longest row ([max]). The number is always written, so the bar never has to be measured by eye.
///
/// [part] fills the start of the bar in the strong colour (the inquiries that became an appointment) and leaves the rest
/// soft, with a gap between them. Without [part] the bar is one colour: soft, or strong when [strong] (the row the
/// eye should land on).
class BarRow extends StatelessWidget {
  const BarRow({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    this.part,
    this.figure,
    this.detail,
    this.strong = false,
    this.badge,
  });

  final String label;
  final int value;

  /// The number as written, when it is more than [value] alone ("5 מתוך 8").
  final String? figure;

  /// The value of the longest row of the list.
  final int max;
  final int? part;

  /// After the number, quiet ("7 לתור").
  final String? detail;
  final bool strong;

  /// Beside the label, such as a small status badge.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      label: [label, figure ?? '$value', ?detail].join(', '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.xs + Space.xxs,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  spacing: Space.sm,
                  children: [
                    Flexible(
                      child: ExcludeSemantics(
                        child: Text(label, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                      ),
                    ),
                    ?badge,
                  ],
                ),
              ),
              const SizedBox(width: Space.md),
              ExcludeSemantics(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: figure ?? '$value', style: AppText.numberSmall.copyWith(color: c.textPrimary)),
                      if (detail != null) TextSpan(text: ' · $detail'),
                    ],
                  ),
                  style: context.under.copyWith(color: c.textSecondary),
                ),
              ),
            ],
          ),
          ExcludeSemantics(child: _Bar(value: value, max: max, part: part, strong: strong, height: 10)),
        ],
      ),
    );
  }
}

/// One row of a [BarTable]: its name, its bar ([value] of the table's longest, [max]) and a figure for every column.
/// [part] and [strong] colour the bar as in [BarRow].
class BarTableRow {
  const BarTableRow({required this.label, required this.value, required this.max, required this.figures, this.part, this.strong = false, this.badge});

  final String label;
  final int value;
  final int max;

  /// As written, one for each of the table's columns.
  final List<String> figures;
  final int? part;
  final bool strong;

  /// After the name, such as a small status badge.
  final Widget? badge;
}

/// Bars that are compared, as a table on a computer's card: every bar starts on the same line, between its name and its
/// numbers, and what a number is stands once above its column. [stacked] is for a narrow card: the bar goes under the
/// name and the numbers, and takes the whole width.
class BarTable extends StatelessWidget {
  const BarTable({super.key, required this.columns, required this.rows, this.legend = const [], this.nameWidth = 150, this.stacked = false});

  /// The columns of numbers: the name, and the width kept for its figures.
  final List<(String name, double width)> columns;
  final List<BarTableRow> rows;

  /// What the colours of a split bar mean.
  final List<ChartKey> legend;
  final double nameWidth;
  final bool stacked;

  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget figure(int i, String text, TextStyle style) => Padding(
      padding: const EdgeInsetsDirectional.only(start: _gap),
      child: SizedBox(
        width: columns[i].$2,
        child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: Text(text, maxLines: 1, style: style)),
      ),
    );
    final quiet = context.meta.copyWith(color: c.textSecondary);
    final header = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        children: [
          if (!stacked) SizedBox(width: nameWidth + _gap),
          Expanded(child: Wrap(spacing: Space.lg, runSpacing: Space.xxs, children: legend)),
          for (var i = 0; i < columns.length; i++) figure(i, columns[i].$1, quiet),
        ],
      ),
    );
    Widget row(BarTableRow r) {
      final name = Wrap(
        spacing: Space.sm,
        runSpacing: Space.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ExcludeSemantics(child: Text(r.label, style: AppText.bodyMedium.copyWith(fontSize: 15, height: 20 / 15, color: c.textPrimary))),
          ?r.badge,
        ],
      );
      final bar = ExcludeSemantics(child: _Bar(value: r.value, max: r.max, part: r.part, strong: r.strong, height: 10));
      final figures = [
        for (final (i, text) in r.figures.indexed)
          ExcludeSemantics(
            child: figure(i, text, i == 0 ? AppText.numberLarge.copyWith(color: c.textPrimary) : AppText.bodyMedium.copyWith(fontSize: 15, color: c.textSecondary)),
          ),
      ];
      return Semantics(
        container: true,
        label: [r.label, for (final (i, text) in r.figures.indexed) '$text ${columns[i].$1}'].join(', '),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: stacked ? const EdgeInsets.only(top: 7, bottom: 10) : const EdgeInsets.symmetric(vertical: Space.xs),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5,
                  children: [Row(children: [Expanded(child: name), ...figures]), bar],
                )
              : Row(
                  children: [
                    SizedBox(width: nameWidth, child: name),
                    const SizedBox(width: _gap),
                    Expanded(child: bar),
                    ...figures,
                  ],
                ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [header, for (final r in rows) row(r)]);
  }
}

/// Steps of one journey as short bars in a table: the step, its bar against the first step, and its number. Meant for
/// the top of a page, where the list is read at a glance.
class StepBars extends StatelessWidget {
  const StepBars({super.key, required this.steps, this.loading = false});

  /// In order; the first is the whole every other step is measured against.
  final List<(String label, int value)> steps;

  /// The numbers are on their way: the steps have their names, and placeholders for bars.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final max = steps.isEmpty ? 0 : steps.first.$2;
    final words = desk ? AppText.bodyMedium.copyWith(fontSize: 15) : AppText.bodySmall;
    final numbers = desk ? AppText.numberLarge : AppText.numberSmall;
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth(), 2: IntrinsicColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final (i, (label, value)) in steps.indexed)
          TableRow(
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(end: desk ? Space.xl : Space.md),
                child: SizedBox(
                  height: desk ? 32 : 28,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(label, style: words.copyWith(color: c.textPrimary)),
                  ),
                ),
              ),
              if (loading)
                FractionallySizedBox(alignment: AlignmentDirectional.centerStart, widthFactor: 1 - i * 0.15, child: const AppSkeleton(height: 10, radius: 4))
              else
                Semantics(label: '$value', child: _Bar(value: value, max: max, strong: true, height: desk ? 10 : 8)),
              Container(
                // On a computer the bars keep their length when the numbers change.
                constraints: BoxConstraints(minWidth: desk ? 64 : 0),
                padding: const EdgeInsetsDirectional.only(start: Space.md),
                child: ExcludeSemantics(
                  child: Text(loading ? '' : '$value', textAlign: TextAlign.end, style: numbers.copyWith(color: c.textPrimary)),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A bar from the start edge, as long as [value] of [max]; its far end is rounded, the end it grows from is square.
class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.max, required this.height, this.part, this.strong = false});

  final int value;
  final int max;
  final int? part;
  final bool strong;
  final double height;

  /// The shortest bar drawn for a value above zero, so a 1 beside a 40 can still be seen.
  static const _least = 0.03;

  @override
  Widget build(BuildContext context) {
    if (value <= 0 || max <= 0) return SizedBox(height: height);
    final won = (part ?? 0).clamp(0, value);
    final rest = value - won;
    final partColor = DataColors.barPart(context);
    final restColor = DataColors.barRest(context);
    const far = BorderRadiusDirectional.horizontal(end: Radius.circular(4));
    Widget segment(Color color, {required bool last}) =>
        DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: last ? far : null));
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: (value / max).clamp(_least, 1.0),
        child: SizedBox(
          height: height,
          child: part == null
              ? segment(strong ? partColor : restColor, last: true)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 2,
                  children: [
                    if (won > 0) Expanded(flex: won, child: segment(partColor, last: rest == 0)),
                    if (rest > 0) Expanded(flex: rest, child: segment(restColor, last: true)),
                  ],
                ),
        ),
      ),
    );
  }
}
