import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_phone.dart';

/// The big sign over an offer the app makes by itself (turn on notifications, install, sign in with a finger). A
/// computer's dialog has its title and needs no sign.
class OfferSign extends StatelessWidget {
  const OfferSign({super.key, required this.icon});

  final AppGlyph icon;

  @override
  Widget build(BuildContext context) {
    if (context.onDesk) return const SizedBox.shrink();
    final c = context.colors;
    return Center(
      child: Container(
        width: 88,
        height: 88,
        margin: const EdgeInsets.only(bottom: Space.lg),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
        child: AppGlyphIcon(icon, size: 44, color: c.textBrand),
      ),
    );
  }
}

/// One reason or one step of such an offer: a glyph and a sentence. A framed tile on a phone; on a computer a plain line,
/// parted from the one above it by a hairline where [divided] (steps to follow one after the other).
class OfferLine extends StatelessWidget {
  const OfferLine({super.key, required this.icon, required this.text, this.number, this.divided = false});

  final AppGlyph icon;
  final String text;

  /// Before the words on a phone, where the tiles do not read as a sequence by themselves.
  final int? number;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final row = Row(
      children: [
        Container(
          width: desk ? 36 : 44,
          height: desk ? 36 : 44,
          decoration: desk
              ? BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.md))
              : BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
          child: AppGlyphIcon(icon, size: desk ? 20 : Sizes.iconMd, color: c.textBrand),
        ),
        SizedBox(width: desk ? 14 : Space.md),
        Expanded(
          child: Text(desk || number == null ? text : '$number. $text', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
        ),
      ],
    );
    if (desk) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: divided ? 10 : 7),
        decoration: divided ? BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))) : null,
        child: row,
      );
    }
    // On a phone the lines stand on the sheet itself, like every other list.
    if (context.onPhone) return Padding(padding: const EdgeInsets.only(bottom: Space.lg), child: row);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(color: c.bgCanvas, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
        child: row,
      ),
    );
  }
}

/// The quiet last word of an offer: where to change one's mind.
class OfferNote extends StatelessWidget {
  const OfferNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => context.onPhone
      ? const SizedBox.shrink()
      : Padding(
          padding: EdgeInsets.only(top: context.onDesk ? Space.xs : 0),
          child: Text(
            text,
            textAlign: context.onDesk ? TextAlign.start : TextAlign.center,
            style: (context.onDesk ? AppText.bodySmall : AppText.caption).copyWith(color: context.colors.textSecondary),
          ),
        );
}
