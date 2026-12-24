import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_controls.dart';
import 'app_desk.dart';
import 'pressable.dart';

/// One of a few looks to choose between, shown instead of described: a live example over its name and a line about it.
/// The chosen tile of a group has a thick outline and a filled mark. [AppExampleTile.toggle] is the same for something
/// that is on or off, with a switch.
///
/// The example is a picture to a screen reader, a finger and the Tab key: the whole tile is the button.
///
/// On a computer's card the tile has no frame of its own: the example is a picture set into the card, with its name
/// under it, and a ring around the picture of the chosen one. [AppExampleTile.toggle] is a line there.
class AppExampleTile extends StatelessWidget {
  const AppExampleTile({
    super.key,
    required this.title,
    required this.note,
    required this.example,
    required this.selected,
    required VoidCallback this.onTap,
  }) : onChanged = null,
       beside = false;

  const AppExampleTile.toggle({
    super.key,
    required this.title,
    required this.note,
    required this.example,
    required bool value,
    required ValueChanged<bool> this.onChanged,
    this.beside = false,
  }) : selected = value,
       onTap = null;

  final String title;
  final String note;

  /// Gives itself a height; the tile gives it its width.
  final Widget example;
  final bool selected;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onChanged;

  /// On a computer's card, there is room for the example, [besideWidth] wide, between the words and the switch.
  /// Otherwise it goes under them.
  final bool beside;

  static const double besideWidth = 320;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final toggles = onChanged != null;
    final outlined = selected && !toggles;
    if (context.onCard) {
      return MergeSemantics(
        child: Semantics(
          inMutuallyExclusiveGroup: toggles ? null : true,
          checked: toggles ? null : selected,
          toggled: toggles ? selected : null,
          child: _DeskTile(this),
        ),
      );
    }
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: toggles ? null : true,
        checked: toggles ? null : selected,
        toggled: toggles ? selected : null,
        child: Pressable(
          onTap: onTap ?? () => onChanged!(!selected),
          isButton: false,
          borderRadius: Radii.lg,
          motion: PressMotion.none,
          builder: (context, pressed) => AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: pressed ? c.bgSubtle : c.bgSurface, borderRadius: Radii.circular(Radii.lg)),
            foregroundDecoration: BoxDecoration(
              borderRadius: Radii.circular(Radii.lg),
              border: Border.all(color: outlined ? c.borderFocus : c.borderDefault, width: outlined ? Strokes.thick : Strokes.thin),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.onPhone ? null : c.bgCanvas,
                          border: Border(bottom: BorderSide(color: c.borderDefault)),
                        ),
                        child: example,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.md),
                  child: Row(
                    crossAxisAlignment: toggles ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                    spacing: toggles ? Space.md : Space.sm,
                    children: [
                      if (!toggles) AppRadio(selected: selected),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.5)),
                            if (note.isNotEmpty) Text(note, style: context.under.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      // The tile takes the tap; the switch only shows it.
                      if (toggles) ExcludeSemantics(child: ExcludeFocus(child: IgnorePointer(child: AppSwitch(value: selected, onChanged: (_) {})))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [AppExampleTile] on a computer's card.
class _DeskTile extends StatefulWidget {
  const _DeskTile(this.tile);

  final AppExampleTile tile;

  @override
  State<_DeskTile> createState() => _DeskTileState();
}

class _DeskTileState extends State<_DeskTile> {
  bool _over = false;
  bool _focused = false;

  /// A ring that stands [away] from what it is around.
  static Widget _ring(Color color, {required double away, required double radius}) => Positioned(
    left: -away,
    right: -away,
    top: -away,
    bottom: -away,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: Radii.circular(radius), border: Border.all(color: color, width: Strokes.thick)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors, tile = widget.tile;
    final toggles = tile.onChanged != null;
    final picture = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: c.bgCanvas, borderRadius: Radii.circular(Radii.inner)),
          foregroundDecoration: BoxDecoration(
            borderRadius: Radii.circular(Radii.inner),
            border: Border.all(color: _over && !(tile.selected && !toggles) ? c.borderStrong : c.borderHair),
          ),
          // The picture is on the page's own colour, not on the card's.
          child: DeskScope(desk: Desk.page, child: ExcludeSemantics(child: ExcludeFocus(child: IgnorePointer(child: tile.example)))),
        ),
        if (tile.selected && !toggles) _ring(c.actionPrimary, away: 4, radius: Radii.inner + 4),
      ],
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tile.title, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.5)),
        Text(tile.note, style: context.under.copyWith(color: c.textSecondary)),
      ],
    );
    final Widget body;
    if (toggles) {
      // The tile takes the tap; the switch only shows it.
      final mark = ExcludeSemantics(child: ExcludeFocus(child: IgnorePointer(child: AppSwitch(value: tile.selected, onChanged: (_) {}))));
      final line = Row(
        children: [
          Expanded(child: words),
          if (tile.beside) ...[const SizedBox(width: Space.lg), SizedBox(width: AppExampleTile.besideWidth, child: picture)],
          const SizedBox(width: Space.lg),
          mark,
        ],
      );
      body = tile.beside ? line : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.md, children: [line, picture]);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          picture,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.sm,
            children: [AppRadio(selected: tile.selected), Expanded(child: words)],
          ),
        ],
      );
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Pressable(
        onTap: tile.onTap ?? () => tile.onChanged!(!tile.selected),
        isButton: false,
        motion: PressMotion.none,
        hoverTint: false,
        onFocusLit: (lit) => setState(() => _focused = lit),
        builder: (_, _) => Stack(
          clipBehavior: Clip.none,
          children: [
            body,
            if (_focused) _ring(c.borderFocus, away: 8, radius: Radii.inner + 8),
          ],
        ),
      ),
    );
  }
}

/// [AppExampleTile]s side by side, [columns] in a row, as high as the highest of their row. [builder] gets the width of
/// one tile.
class AppExampleGrid extends StatelessWidget {
  const AppExampleGrid({super.key, required this.columns, required this.count, required this.builder});

  /// How many stand side by side in this much room.
  final int Function(double width) columns;
  final int count;
  final Widget Function(int index, double width) builder;

  static const double gap = Space.md;

  /// On a computer's card the tiles have no frame, so they stand further apart.
  static const double deskGap = Space.lg, deskRunGap = 20;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final card = context.onCard, gap = card ? deskGap : AppExampleGrid.gap;
      final n = columns(box.maxWidth), width = (box.maxWidth - gap * (n - 1)) / n;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: card ? deskRunGap : gap,
        children: [
          for (var from = 0; from < count; from += n)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  for (var i = from; i < from + n; i++) SizedBox(width: width, child: i < count ? builder(i, width) : null),
                ],
              ),
            ),
        ],
      );
    },
  );
}
