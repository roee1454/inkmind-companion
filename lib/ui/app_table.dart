import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_menu.dart';
import 'pressable.dart';

/// A column of an [AppTable]: its heading and its share of the width.
class AppTableColumn {
  const AppTableColumn(this.label, {this.flex = 1});
  final String label;
  final int flex;
}

/// A row of an [AppTable]: one cell per column, what a click opens, what a right click offers.
class AppTableRow {
  const AppTableRow({required this.cells, this.onTap, this.menu = const [], this.semanticLabel, this.emphasized = false});
  final List<Widget> cells;

  /// A row that asks for attention (unread): a light tint of the accent.
  final bool emphasized;
  final VoidCallback? onTap;
  final List<AppMenuEntry> menu;
  final String? semanticLabel;
}

/// Rows with the same fields read best as a table on a computer: a heading row, then one line per item, aligned in
/// columns, highlighted under the mouse. A phone shows the same items as cards instead.
class AppTable extends StatelessWidget {
  const AppTable({super.key, required this.columns, required this.rows, this.showHeader = true});

  final List<AppTableColumn> columns;
  final List<AppTableRow> rows;

  /// Off for several tables stacked under their own headings (a day each), where the column names would repeat.
  final bool showHeader;

  /// What a paged table counts with ([PagedList.table]). A line is at least this high. Every line under another carries a
  /// hairline, so a line that is full to the brim (a 40 px control in it: an icon button, an avatar) is one more.
  static const double lineExtent = 56;

  /// The frame around the lines, top and bottom together.
  static const double frameExtent = 2;

  /// The heading row with the column names.
  static const double headerExtent = 32;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget line(List<Widget> cells) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < columns.length; i++)
          Expanded(
            flex: columns[i].flex,
            child: Padding(padding: const EdgeInsetsDirectional.only(end: Space.md), child: i < cells.length ? cells[i] : const SizedBox()),
          ),
      ],
    );
    return Container(
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.md),
        border: Border.all(color: c.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader)
            Container(
              color: c.bgSubtle,
              padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
              child: line([for (final col in columns) Text(col.label, style: AppText.labelSmall.copyWith(color: c.textSecondary))]),
            ),
          for (final (i, r) in rows.indexed)
            AppContextMenu(
              entries: r.menu,
              child: Pressable(
                onTap: r.onTap,
                borderRadius: Radii.none,
                motion: PressMotion.none,
                semanticLabel: r.semanticLabel,
                builder: (_, pressed) => Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
                  decoration: BoxDecoration(
                    color: pressed ? c.bgSubtle : r.emphasized ? c.bgAccentSubtle.withValues(alpha: 0.45) : null,
                    border: showHeader || i > 0 ? Border(top: BorderSide(color: c.borderDefault)) : null,
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  child: line(r.cells),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
