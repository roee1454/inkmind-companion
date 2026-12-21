import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The studio's own hand-drawn icons ("flash colour" style: 2.3 stroke on a 24px grid, round ends, a tinted fill
/// shifted a little off the outline like a tattoo flash sheet). Source SVGs are in `assets/icons/`.
///
/// Only the main navigation is drawn so far; every other icon is still an [AppIcons] stock glyph. Once the whole set
/// exists, [AppIcons] goes away. Draw a new one on the same grid, with the stroke `currentColor` and the tint fill
/// `#FF00FF` (the placeholder [AppGlyphIcon] swaps for a soft tint of the icon colour).
class AppGlyph {
  const AppGlyph._(this.name);

  final String name;

  String get asset => 'assets/icons/$name.svg';

  static const home = AppGlyph._('home');
  static const chat = AppGlyph._('chat');
  static const calendar = AppGlyph._('calendar');
  static const projects = AppGlyph._('projects');
  static const more = AppGlyph._('more');
  static const customers = AppGlyph._('customers');
  static const payments = AppGlyph._('payments');
  static const bell = AppGlyph._('bell');
  static const settings = AppGlyph._('settings');

  static const all = [
    home,
    chat,
    calendar,
    projects,
    more,
    customers,
    payments,
    bell,
    settings,
  ];
}

class _TintMapper extends ColorMapper {
  const _TintMapper(this.tint);

  static const _placeholder = Color(0xFFFF00FF);
  final Color tint;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => color == _placeholder ? tint : color;

  @override
  bool operator ==(Object other) => other is _TintMapper && other.tint == tint;

  @override
  int get hashCode => tint.hashCode;
}

/// Draws an [AppGlyph] the way [Icon] draws a font icon: size and colour come from the surrounding [IconTheme]
/// unless given.
class AppGlyphIcon extends StatelessWidget {
  const AppGlyphIcon(this.glyph, {super.key, this.size, this.color});

  final AppGlyph glyph;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? const Color(0xFF000000);
    return SvgPicture.asset(
      glyph.asset,
      width: s,
      height: s,
      theme: SvgTheme(currentColor: c),
      colorMapper: _TintMapper(c.withValues(alpha: 0.22)),
      excludeFromSemantics: true,
    );
  }
}

/// A navigation icon: the hand-drawn [glyph] when there is one, the stock [icon] until the rest of the set is drawn.
Widget navIcon({
  required IconData icon,
  AppGlyph? glyph,
  double? size,
  Color? color,
}) => glyph == null
    ? Icon(icon, size: size, color: color)
    : AppGlyphIcon(glyph, size: size, color: color);
