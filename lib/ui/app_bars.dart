import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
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
                  style: AppText.bodySmall.copyWith(color: c.textSecondary),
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

/// Steps of one journey as short bars in a table: the step, its bar against the first step, and its number. Meant for
/// the top of a page, where the list is read at a glance.
class StepBars extends StatelessWidget {
  const StepBars({super.key, required this.steps});

  /// In order; the first is the whole every other step is measured against.
  final List<(String label, int value)> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final max = steps.isEmpty ? 0 : steps.first.$2;
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth(), 2: IntrinsicColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final (label, value) in steps)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Space.md),
                child: SizedBox(
                  height: 28,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(label, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
                  ),
                ),
              ),
              Semantics(label: '$value', child: _Bar(value: value, max: max, strong: true, height: 8)),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: Space.md),
                child: ExcludeSemantics(
                  child: Text('$value', textAlign: TextAlign.end, style: AppText.numberSmall.copyWith(color: c.textPrimary)),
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
