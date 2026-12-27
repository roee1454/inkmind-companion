import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';

import 'app_desk.dart';
import 'app_lift.dart';
import 'app_menu.dart';
import 'motion/ink_pull.dart';

/// A row or a card of a list with what can be done to it: pulled aside ([AppPullRow]) or held ([AppLift]) with a finger,
/// and the right mouse button on a computer ([AppContextMenu]).
///
/// A card stands inside the page's gutters, but the paper that is pulled away is the page itself: with [gutter] the strip
/// reaches both edges of the screen, and with [gap] it takes the space around the card, half of it above and half below.
class AppTouchRow extends StatelessWidget {
  const AppTouchRow({super.key, this.left = const [], this.right = const [], required this.menu, this.gutter = 0, this.gap = 0, this.inset = 0, this.radius = 0, required this.child});

  final List<PullAction> left;
  final List<PullAction> right;
  final List<AppMenuEntry> Function() menu;

  /// How far the list is held in from the edges of the screen on each side.
  final double gutter;

  /// The space between this card and the next one.
  final double gap;

  /// See [AppLift]: a row that spans the page turns into a card while it is held.
  final double inset;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final around = EdgeInsets.symmetric(vertical: gap / 2);
    if (context.onDesk) {
      final card = AppContextMenu(entries: menu(), child: child);
      return gap == 0 ? card : Padding(padding: around, child: card);
    }
    final held = AppLift(entries: menu, inset: inset, radius: radius, child: child);
    if (gutter == 0) return AppPullRow(left: left, right: right, child: gap == 0 ? held : Padding(padding: around, child: held));
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + gutter * 2;
        return OverflowBox(
          minWidth: wide,
          maxWidth: wide,
          fit: OverflowBoxFit.deferToChild,
          child: AppPullRow(
            left: left,
            right: right,
            child: Padding(padding: around + EdgeInsets.symmetric(horizontal: gutter), child: held),
          ),
        );
      },
    );
  }
}
