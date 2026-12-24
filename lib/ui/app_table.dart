import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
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
  const AppTableRow({required this.cells, this.onTap, this.menu = const [], this.semanticLabel, this.emphasized = false, this.warning = false});
  final List<Widget> cells;

  /// A row that asks for attention (unread): a light tint of the accent.
  final bool emphasized;

  /// A row that waits for somebody to act (a session to close): the warning tint.
  final bool warning;
  final VoidCallback? onTap;
  final List<AppMenuEntry> menu;
  final String? semanticLabel;
}

/// Rows with the same fields read best as a table on a computer: a heading row, then one line per item, aligned in
/// columns, highlighted under the mouse. A phone shows the same items as cards instead.
class AppTable extends StatelessWidget {
  const AppTable({super.key, required this.columns, required this.rows, this.showHeader = true, this.arrows = false, this.footer});

  final List<AppTableColumn> columns;
  final List<AppTableRow> rows;

  /// Off for several tables stacked under their own headings (a day each), where the column names would repeat.
  final bool showHeader;

  /// What a paged table counts with ([PagedList.table]). A line is at least this high. Every line under another carries a
  /// hairline, so a line that is full to the brim (a 40 px control in it: an icon button, an avatar) is one more.
  static const double lineExtent = 56;

  /// The frame around the lines, top and bottom together. The card look has none.
  static double frameExtent(BuildContext context) => context.onDesk ? 0 : 2;

  /// The heading row with the column names.
  static double headerExtent(BuildContext context) => context.onDesk ? 36 : 32;

  /// For a table that stands inside a page, where nothing else says that its rows lead on: a row that opens something
  /// ends with an arrow, and one with a [AppTableRow.menu] with a ⋮ that opens it (the right click still does).
  final bool arrows;

  /// A last line under the rows ("4 more"), when the table shows only some of them.
  final Widget? footer;

  static const double _endWidth = 32;

  Widget? _end(AppColors c, AppTableRow r) {
    if (r.menu.isNotEmpty) {
      return AppMenuButton(
        entries: r.menu,
        builder: (_, toggle) => Pressable(
          onTap: toggle,
          borderRadius: Radii.sm,
          semanticLabel: 'אפשרויות נוספות',
          builder: (_, _) => SizedBox(height: 32, child: Center(child: AppGlyphIcon(AppIcons.moreVertical, size: 20, color: c.iconSecondary))),
        ),
      );
    }
    return r.onTap == null ? null : Center(child: AppGlyphIcon(AppIcons.forward, size: 20, color: c.iconSecondary));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    // On a card the lines are the card's own: no frame, and a tinted line is rounded.
    final card = context.onCard;
    final edge = EdgeInsets.symmetric(horizontal: card ? 10 : desk ? DeskSizes.edge : Space.lg);
    final rule = desk ? c.borderHair : c.borderDefault;
    Widget line(List<Widget> cells, {Widget? end}) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < columns.length; i++)
          Expanded(
            flex: columns[i].flex,
            child: Padding(padding: const EdgeInsetsDirectional.only(end: Space.md), child: i < cells.length ? cells[i] : const SizedBox()),
          ),
        if (arrows) SizedBox(width: _endWidth, child: end),
      ],
    );
    return Container(
      decoration: card
          ? null
          : BoxDecoration(
              color: c.bgSurface,
              borderRadius: Radii.circular(desk ? Radii.card : Radii.md),
              border: desk ? null : Border.all(color: c.borderDefault),
              boxShadow: desk ? DeskShadows.card(context) : null,
            ),
      clipBehavior: card ? Clip.none : Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader)
            Container(
              color: desk ? null : c.bgSubtle,
              height: headerExtent(context),
              alignment: AlignmentDirectional.centerStart,
              padding: edge,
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
                  padding: edge.copyWith(top: Space.sm, bottom: Space.sm),
                  decoration: BoxDecoration(
                    color: r.warning
                        ? c.bgWarningSubtle.withValues(alpha: pressed ? 1 : 0.6)
                        : pressed
                        ? c.bgSubtle
                        : r.emphasized
                        ? c.bgAccentSubtle.withValues(alpha: 0.45)
                        : null,
                    border: showHeader || i > 0 ? Border(top: BorderSide(color: rule)) : null,
                  ),
                  alignment: AlignmentDirectional.centerStart,
                  child: line(r.cells, end: _end(c, r)),
                ),
              ),
            ),
          if (footer != null)
            Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              decoration: BoxDecoration(border: Border(top: BorderSide(color: rule))),
              child: footer,
            ),
        ],
      ),
    );
  }
}
