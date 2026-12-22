import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_controls.dart';
import 'pressable.dart';

/// One of a few looks to choose between, shown instead of described: a live example over its name and a line about it.
/// The chosen tile of a group has a thick outline and a filled mark. [AppExampleTile.toggle] is the same for something
/// that is on or off, with a switch.
///
/// The example is a picture to a screen reader and to a finger: the whole tile is the button.
class AppExampleTile extends StatelessWidget {
  const AppExampleTile({
    super.key,
    required this.title,
    required this.note,
    required this.example,
    required this.selected,
    required VoidCallback this.onTap,
  }) : onChanged = null;

  const AppExampleTile.toggle({
    super.key,
    required this.title,
    required this.note,
    required this.example,
    required bool value,
    required ValueChanged<bool> this.onChanged,
  }) : selected = value,
       onTap = null;

  final String title;
  final String note;

  /// Gives itself a height; the tile gives it its width.
  final Widget example;
  final bool selected;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final toggles = onChanged != null;
    final outlined = selected && !toggles;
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
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.bgCanvas,
                        border: Border(bottom: BorderSide(color: c.borderDefault)),
                      ),
                      child: example,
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
                            Text(note, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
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

/// [AppExampleTile]s side by side, [columns] in a row, as high as the highest of their row. [builder] gets the width of
/// one tile.
class AppExampleGrid extends StatelessWidget {
  const AppExampleGrid({super.key, required this.columns, required this.count, required this.builder});

  /// How many stand side by side in this much room.
  final int Function(double width) columns;
  final int count;
  final Widget Function(int index, double width) builder;

  static const double gap = Space.md;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = columns(box.maxWidth), width = (box.maxWidth - gap * (n - 1)) / n;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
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
