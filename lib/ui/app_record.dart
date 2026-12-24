import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_desk.dart';
import 'app_list.dart' show SectionHeader;

/// The scrolling page of one record beside its list on a computer (a project, a customer, a team member): [header] and
/// [top] across the page, [main] (its tables) in the wide column, and [side] (what it is related to, its details) in a narrow rail at
/// the end. [rest] continues the main column.
///
/// When the page is too narrow for a rail (a laptop) everything stands in one column, and [side] comes before [rest], so
/// the links to related records are not pushed under a long table.
class RecordColumns extends StatelessWidget {
  const RecordColumns({super.key, required this.main, required this.side, this.header, this.top = const [], this.rest = const [], this.sideStacked});

  /// The record's name and actions: stays in place while the page scrolls under it.
  final Widget? header;

  /// Across the whole page, above the columns.
  final List<Widget> top;

  /// Sections, spaced by the layout itself. The same goes for [side] and [rest].
  final List<Widget> main;
  final List<Widget> side;
  final List<Widget> rest;

  /// The order of [side]'s sections when they stand under [main]; without it, the rail's order.
  final List<Widget>? sideStacked;

  /// From this width the page has room for this layout at all; a narrower pane shows the record as a phone does.
  static const double minWidth = 680;
  static const double railFrom = 980;
  static const double railWidth = 346;
  static const double _maxWidth = 1400;
  static const double _gap = Space.xl;

  static Widget _column(List<Widget> sections) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: _gap, children: sections);

  static Widget _centred(Widget child) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: _maxWidth), child: child));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.md),
            child: _centred(header!),
          ),
        Expanded(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(Space.xl, header == null ? Space.lg : Space.sm, Space.xl, Space.xxl),
            child: _centred(
              _column([
                ...top,
                if (box.maxWidth >= railFrom)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _column([...main, ...rest])),
                      const SizedBox(width: Space.xl),
                      SizedBox(width: railWidth, child: _column(side)),
                    ],
                  )
                else
                  _column([...main, ...sideStacked ?? side, ...rest]),
              ]),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The head of a [RecordColumns] page: who or what this is with its badges, a line of links to who it belongs to, and
/// what can be done with it at the end of the row.
class RecordHeader extends StatelessWidget {
  const RecordHeader({super.key, required this.title, this.leading, this.badges = const [], this.details = const [], this.actions = const []});

  /// A person's picture.
  final Widget? leading;
  final String title;
  final List<Widget> badges;

  /// Links and small facts under the title.
  final List<Widget> details;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: Space.lg)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.xs,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Semantics(
                      header: true,
                      child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleLarge.copyWith(color: context.onDesk ? c.textBrand : c.textPrimary)),
                    ),
                  ),
                  for (final b in badges) ...[const SizedBox(width: Space.sm), b],
                ],
              ),
              if (details.isNotEmpty)
                Wrap(
                  // Space alone sets them apart: a dot would be left hanging at the end of a line that wraps.
                  spacing: Space.lg,
                  runSpacing: Space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: details,
                ),
            ],
          ),
        ),
        const SizedBox(width: Space.lg),
        Row(mainAxisSize: MainAxisSize.min, spacing: Space.sm, children: actions),
      ],
    );
  }
}

/// A titled part of a [RecordColumns] page.
class RecordSection extends StatelessWidget {
  const RecordSection({super.key, required this.title, required this.child, this.actionLabel, this.onAction});

  final String title;
  final Widget child;

  /// A link at the end of the title's line: add one, see them all.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.sm,
    children: [SectionHeader(title: title, actionLabel: actionLabel, onAction: onAction), child],
  );
}

/// One figure of a record: what it is in small words, and the figure itself. [tone] tints it when the figure asks for
/// something (danger for money owed, warning for things that wait).
class AppStat {
  const AppStat(this.label, this.value, {this.tone = StatusTone.neutral});

  final String label;
  final String value;
  final StatusTone tone;
}

/// A row of figures, equally wide, above the table they sum up.
class AppStatRow extends StatelessWidget {
  const AppStatRow({super.key, required this.stats});

  final List<AppStat> stats;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tile(AppStat s) {
      final (background, tint) = statusToneColors(c, s.tone);
      final ink = s.tone == StatusTone.neutral ? null : tint;
      return Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
          decoration: BoxDecoration(color: s.tone == StatusTone.neutral ? context.inset : background, borderRadius: Radii.circular(context.onDesk ? Radii.inner : Radii.md)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption.copyWith(color: ink ?? c.textSecondary)),
              // A long figure (a price range) shrinks to its tile instead of being cut: half a sum of money is a wrong one.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(s.value, maxLines: 1, style: AppText.titleSmall.copyWith(color: ink ?? c.textPrimary)),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        for (final (i, s) in stats.indexed) ...[if (i > 0) const SizedBox(width: Space.md), Expanded(child: tile(s))],
      ],
    );
  }
}
