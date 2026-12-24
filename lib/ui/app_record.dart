import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_badge.dart';
import 'app_desk.dart';
import 'app_feedback.dart' show AppSkeleton;
import 'app_link.dart' show AppLinkText;
import 'app_table.dart' show AppTable;

/// The scrolling page of one record beside its list on a computer (a project, a customer, a team member): [header] and
/// [top] across the page, [main] (its tables) in the wide column, and [side] (what it is related to, its details) in a narrow rail at
/// the end. [rest] continues the main column.
///
/// When the page is too narrow for a rail (a laptop) everything stands one under the other, and [side] comes before [rest],
/// so the links to related records are not pushed under a long table. Two of its sections stand side by side there, while
/// they still have room for their words.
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

  /// For a record that still has the phone's page of its own: from this width there is room for this layout.
  static const double minWidth = 680;

  /// Under this width a page is as narrow as a phone's: names, links and actions one under the other, short tables.
  static const double narrowUnder = 600;
  static const double railFrom = 980;
  static const double railWidth = 300;
  static const double _maxWidth = 1400;
  static const double _gap = 30;

  static Widget _column(List<Widget> sections) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: _gap, children: sections);

  static Widget _centred(Widget child) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: _maxWidth), child: child));

  /// [sections] in two columns, the first at the start, the second beside it, the third under the first.
  static Widget _pairs(List<Widget> sections) => sections.length < 2
      ? _column(sections)
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.xxl,
          children: [
            for (var half = 0; half < 2; half++)
              Expanded(child: _column([for (final (i, s) in sections.indexed) if (i % 2 == half) s])),
          ],
        );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final stacked = sideStacked ?? side;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.xl, 20, Space.xl, 14),
              child: _centred(header!),
            ),
          Expanded(
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(DeskSizes.edge, header == null ? 20 : Space.sm, DeskSizes.edge, Space.xl),
              child: _centred(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 22,
                  children: [
                    ...top,
                    if (box.maxWidth >= railFrom)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _column([...main, ...rest])),
                          const SizedBox(width: 36),
                          SizedBox(width: railWidth, child: _column(side)),
                        ],
                      )
                    else
                      _column([
                        ...main,
                        if (box.maxWidth < narrowUnder) ...stacked else if (stacked.isNotEmpty) _pairs(stacked),
                        ...rest,
                      ]),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// The head of a [RecordColumns] page: who or what this is with its badges, what can be done with it at the end of the
/// row, and a line of links to who it belongs to. In a narrow page the actions take a row of their own, under the links; a
/// person's picture and name share the first row there, and the rest has the whole width.
class RecordHeader extends StatelessWidget {
  const RecordHeader({super.key, required this.title, this.subtitle, this.leading, this.badges = const [], this.details = const [], this.actions = const [], this.titleLines = 1, this.badgesWrap = false});

  /// A person's picture.
  final Widget? leading;
  final String title;

  /// Lines the title may take; more for a person's name, which nobody else on the page repeats in full. A long one is then
  /// also a size smaller.
  final int titleLines;
  /// What this person is here for, quietly under the name.
  final String? subtitle;
  final List<Widget> badges;

  /// A single badge too goes under a name that needs the whole line, instead of taking room from it.
  final bool badgesWrap;

  /// Links and small facts under the title.
  final List<Widget> details;
  final List<Widget> actions;

  static const int _longTitle = 28;

  /// Narrower than this, the actions stand on a row of their own.
  static const double stacksUnder = RecordColumns.narrowUnder - 2 * Space.xl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.colors;
      final narrow = box.maxWidth < stacksUnder;
      final heading = Semantics(
        header: true,
        child: Text(
          title,
          maxLines: titleLines,
          overflow: TextOverflow.ellipsis,
          style: (titleLines > 1 && title.length > _longTitle ? AppText.titleMedium : AppText.titleLarge).copyWith(color: context.onDesk ? c.textBrand : c.textPrimary),
        ),
      );
      // One badge always stays beside the name. Several can be wider than what the actions leave, and then go under it.
      final name = badges.length > 1 || (badgesWrap && badges.isNotEmpty)
          ? Wrap(spacing: 10, runSpacing: Space.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [heading, ...badges])
          : Row(
              children: [
                Flexible(child: heading),
                for (final b in badges) ...[const SizedBox(width: 10), b],
              ],
            );
      final does = Row(mainAxisSize: MainAxisSize.min, spacing: 10, children: actions);
      final beside = leading != null && !narrow;
      return Row(
        children: [
          if (beside) ...[leading!, const SizedBox(width: Space.lg)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (narrow && leading != null)
                  Row(children: [leading!, const SizedBox(width: Space.md), Expanded(child: name)])
                else if (narrow || actions.isEmpty)
                  name
                else
                  Row(children: [Expanded(child: name), const SizedBox(width: Space.lg), does]),
                if (subtitle != null) Text(subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
                if (details.isNotEmpty) ...[
                  SizedBox(height: narrow && leading != null ? 10 : 6),
                  Wrap(
                    // Space alone sets them apart: a dot would be left hanging at the end of a line that wraps.
                    spacing: 18,
                    runSpacing: Space.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: details,
                  ),
                ],
                if (narrow && actions.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  // Two long labels in the narrowest page shrink a little rather than run over its edge.
                  FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: does),
                ],
              ],
            ),
          ),
        ],
      );
    },
  );
}

/// A titled part of a [RecordColumns] page.
class RecordSection extends StatelessWidget {
  const RecordSection({super.key, required this.title, required this.child, this.actionLabel, this.onAction, this.beside, this.atEnd});

  final String title;
  final Widget child;

  /// A quiet fact after the title (how far a project is).
  final Widget? beside;

  /// The state of the whole part at the end of the title's line, where another part has its link (a declaration's badge).
  final Widget? atEnd;

  /// A link at the end of the title's line: add one, see them all.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  spacing: 14,
                  children: [
                    Flexible(
                      child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleSmall.copyWith(color: context.onDesk ? c.textBrand : c.textPrimary)),
                    ),
                    if (beside != null) Flexible(child: beside!),
                  ],
                ),
              ),
              if (atEnd != null) ...[const SizedBox(width: Space.md), atEnd!],
              if (actionLabel != null) ...[const SizedBox(width: Space.md), AppLinkText(actionLabel!, onTap: onAction)],
            ],
          ),
        ),
        child,
      ],
    );
  }
}

/// One figure of a record: what it is in small words, and the figure itself. [tone] tints it when the figure asks for
/// something (danger for money owed, warning for things that wait).
class AppStat {
  const AppStat(this.label, this.value, {this.tone = StatusTone.neutral});

  final String label;
  final String value;
  final StatusTone tone;
}

/// A row of figures, equally wide, above the table they sum up. In a narrow page they stand two in a row, and so does a
/// row that would squeeze a sum.
class AppStatRow extends StatelessWidget {
  const AppStatRow({super.key, required this.stats});

  final List<AppStat> stats;

  static const double _minTile = 108;

  /// How many of [count] tiles stand side by side in [width].
  static int across(double width, int count) => (width + Space.md) ~/ (_minTile + Space.md) >= count ? count : 2;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tile(AppStat s) {
      final (background, tint) = statusToneColors(c, s.tone);
      final ink = s.tone == StatusTone.neutral ? null : tint;
      return Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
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

    return LayoutBuilder(
      builder: (context, box) {
        final across = AppStatRow.across(box.maxWidth, stats.length);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.md,
          children: [
            for (var i = 0; i < stats.length; i += across)
              Row(
                spacing: Space.md,
                children: [for (final s in stats.skip(i).take(across)) Expanded(child: tile(s))],
              ),
          ],
        );
      },
    );
  }
}

/// The tiles of an [AppStatRow] while their figures load, in the rows they will stand in.
class AppStatRowSkeleton extends StatelessWidget {
  const AppStatRowSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
      decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.sm,
          children: [AppSkeleton(width: 48, height: 11), AppSkeleton(width: 80, height: 18)],
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final across = AppStatRow.across(box.maxWidth, count);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.md,
          children: [
            for (var i = 0; i < count; i += across)
              Row(
                spacing: Space.md,
                children: [for (var n = i; n < i + across && n < count; n++) Expanded(child: tile)],
              ),
          ],
        );
      },
    );
  }
}

/// A part of a [RecordColumns] page while it loads: its title, when the page itself is loading too, and lines as high as a
/// table's.
class RecordLinesSkeleton extends StatelessWidget {
  const RecordLinesSkeleton({super.key, this.lines = 2, this.titled = true});
  final int lines;
  final bool titled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (titled) const Padding(padding: EdgeInsets.only(bottom: Space.md), child: AppSkeleton(width: 96, height: 18)),
      for (var i = 0; i < lines; i++)
        Container(
          height: AppTable.lineExtent,
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.borderHair))),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: Space.lg,
            children: [Flexible(child: AppSkeleton.line(width: 140)), Flexible(child: AppSkeleton.line(width: 90))],
          ),
        ),
    ],
  );
}
