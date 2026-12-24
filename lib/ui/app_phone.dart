import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';

/// PROTOTYPE: groups of rows as raised cards instead of plain rows on the page, to show the two side by side.
const phoneGroupsRaised = bool.fromEnvironment('PHONE_CARDS');

/// The phone's look: one white ground for the page, its lists, menus and sheets. What floats over it (the header, the
/// navigation, a sheet, a card that is one thing to act on) says so with a shadow and never with another colour.
extension PhoneContext on BuildContext {
  bool get onPhone => Desk.of(this) == Desk.none && MediaQuery.sizeOf(this).width < Breakpoints.desktop;

  /// The one line that may stand under a name. On a phone it is larger and heavier, because it is there only when it says
  /// something about this very thing (its time, its sum, its last message) and never to explain the name.
  TextStyle get under => onPhone ? AppText.under : AppText.bodySmall;

  /// Words that explain a name. A computer has the room for them; a phone leaves them out, and the name says it by itself.
  String? explain(String? text) => onPhone ? null : text;

  /// The side padding of a line that stands in a group: none on a phone, where the group has no edge of its own.
  double get groupInset => onPhone && !phoneGroupsRaised ? 0 : Space.lg;

  /// A time, a count, a unit beside something.
  TextStyle get meta => onPhone ? AppText.meta : AppText.caption;
}

abstract final class PhoneShadows {
  /// Under a card that is one thing to act on.
  static List<BoxShadow> card(BuildContext context) => Theme.of(context).brightness == Brightness.dark
      ? const []
      : const [
          BoxShadow(color: Color(0x0F0A1F4D), offset: Offset(0, 1), blurRadius: 3),
          BoxShadow(color: Color(0x240A1F4D), offset: Offset(0, 8), blurRadius: 20, spreadRadius: -8),
        ];
}

/// The surface of a card on a phone: the page's own white, a hairline and a soft shadow.
BoxDecoration phoneCard(BuildContext context, {double radius = Radii.card, Color? border}) => BoxDecoration(
  color: context.colors.bgSurface,
  borderRadius: Radii.circular(radius),
  border: Border.all(color: border ?? context.colors.borderDefault),
  boxShadow: PhoneShadows.card(context),
);

/// The frame of a card that is one thing to act on: raised on a phone, an outlined panel elsewhere.
BoxDecoration cardFrame(BuildContext context, {bool pressed = false, Color? border, double radius = Radii.lg, double width = Strokes.thin}) {
  final c = context.colors;
  if (context.onPhone) {
    final card = phoneCard(context, border: border);
    return card.copyWith(color: pressed ? c.bgSubtle : null, border: Border.all(color: border ?? c.borderDefault, width: width));
  }
  return BoxDecoration(
    color: pressed ? c.bgSubtle : c.bgSurface,
    borderRadius: Radii.circular(radius),
    border: Border.all(color: border ?? c.borderDefault, width: width),
  );
}

/// The frame of a group of facts: none on a phone, where they stand on the page, an outlined panel elsewhere.
BoxDecoration groupFrame(BuildContext context, {double radius = Radii.lg}) {
  if (context.onPhone) return phoneGroupsRaised ? phoneCard(context) : const BoxDecoration();
  return BoxDecoration(
    color: context.colors.bgSurface,
    borderRadius: Radii.circular(radius),
    border: Border.all(color: context.colors.borderDefault),
  );
}

/// The shadow a phone's header throws on what scrolls under it, a little deeper once something is under it.
class HeaderShadow extends StatefulWidget {
  const HeaderShadow({super.key, required this.child});

  final Widget child;

  @override
  State<HeaderShadow> createState() => _HeaderShadowState();
}

class _HeaderShadowState extends State<HeaderShadow> {
  bool _under = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis == Axis.vertical && n.depth == 0) {
      final under = n.metrics.pixels > 2;
      if (under != _under) setState(() => _under = under);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (!context.onPhone) return widget.child;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFF000000) : const Color(0xFF0A1F4D);
    final depth = dark ? 0.55 : (_under ? 0.17 : 0.10);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 14,
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    // Falls off like a blur does, and not in a straight line.
                    colors: [for (final f in const [1.0, 0.45, 0.14, 0.0]) ink.withValues(alpha: depth * f)],
                    stops: const [0, 0.3, 0.65, 1],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
