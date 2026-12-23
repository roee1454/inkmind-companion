import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';
import 'app_glyph.dart';

enum AvatarSize {
  small(32),
  medium(40),
  large(56);

  const AvatarSize(this.dimension);
  final double dimension;
}

/// Soft background + readable text pairs for per-customer avatar colours.
/// Each hue has a light-mode pair and a dark-mode pair.
class _AvatarHue {
  const _AvatarHue(this.lightBg, this.lightFg, this.darkBg, this.darkFg);
  final Color lightBg;
  final Color lightFg;
  final Color darkBg;
  final Color darkFg;
}

const _avatarHues = <_AvatarHue>[
  _AvatarHue(Color(0xFFDCE7F7), Color(0xFF1B3A6B), Color(0xFF1E3A5F), Color(0xFFBFD4F2)), // blue
  _AvatarHue(Color(0xFFD7F0E3), Color(0xFF14532D), Color(0xFF14412B), Color(0xFFB7E4C9)), // green
  _AvatarHue(Color(0xFFFDE9C4), Color(0xFF7A4A06), Color(0xFF4A3510), Color(0xFFF6D597)), // amber
  _AvatarHue(Color(0xFFFAD9DF), Color(0xFF8A1F3A), Color(0xFF4F1E2B), Color(0xFFF3BCC8)), // rose
  _AvatarHue(Color(0xFFE6DCF8), Color(0xFF4A2B86), Color(0xFF38275C), Color(0xFFD3C3F2)), // violet
  _AvatarHue(Color(0xFFD2EFF1), Color(0xFF0F5560), Color(0xFF123F45), Color(0xFFB0E1E6)), // teal
  _AvatarHue(Color(0xFFFFE0CF), Color(0xFF8A3A10), Color(0xFF5A2E18), Color(0xFFF8C6A9)), // orange
  _AvatarHue(Color(0xFFE0E6F8), Color(0xFF2F3E8C), Color(0xFF2A3263), Color(0xFFC6D0F3)), // indigo
];

/// Stable (same on every run and device) hue pick for [key].
_AvatarHue _hueFor(String key) {
  var h = 0x811C9DC5; // FNV-1a
  for (final unit in key.codeUnits) {
    h = ((h ^ unit) * 0x01000193) & 0x7FFFFFFF;
  }
  return _avatarHues[h % _avatarHues.length];
}

/// The soft background and readable ink of the colour [key] maps to, the same pair an [AppAvatar] with that `colorKey` gets.
/// Used wherever a person needs a stable colour of their own, such as an artist's blocks in the week grid.
(Color bg, Color fg) personColors(String key, {required bool dark}) {
  final h = _hueFor(key);
  return dark ? (h.darkBg, h.darkFg) : (h.lightBg, h.lightFg);
}

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.initials,
    this.image,
    this.size = AvatarSize.medium,
    this.ring = false,
    this.colorKey,
    this.blackened = false,
  });

  /// One or two letters. Ignored when [image] is set.
  final String? initials;
  final ImageProvider? image;
  final AvatarSize size;

  /// Surface-coloured outline, used when avatars overlap.
  final bool ring;

  /// When set, the initials circle gets a colour picked from this key, so the
  /// same customer always has the same colour. Pass the customer id (or name).
  /// Leave null for staff and the signed-in user, who keep the brand colour.
  final String? colorKey;

  /// A blacklisted customer: the circle is inked black, whatever colour the customer had, and a [WarningMark] sits on
  /// its corner. Nothing else in the app is drawn this way, so it reads before the name does.
  final bool blackened;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (blackened) return _blackened(c, dark);
    final key = colorKey?.trim();
    final hue = key == null || key.isEmpty ? null : _hueFor(key);
    final style = switch (size) {
      AvatarSize.small => AppText.labelSmall,
      AvatarSize.medium => AppText.labelMedium,
      AvatarSize.large => AppText.titleSmall,
    };
    final hasImage = image != null;
    final placeholder = initials == null && !hasImage;
    return Container(
      width: size.dimension,
      height: size.dimension,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: hasImage || placeholder
            ? c.bgSubtle
            : hue == null
            ? c.bgAccentSubtle
            : (dark ? hue.darkBg : hue.lightBg),
        image: hasImage ? DecorationImage(image: image!, fit: BoxFit.cover) : null,
        border: ring ? Border.all(color: c.bgSurface, width: 2) : null,
      ),
      child: hasImage
          ? null
          : placeholder
          ? AppGlyphIcon(AppIcons.user, size: size.dimension / 2, color: c.iconSecondary)
          : Text(initials!, style: style.copyWith(color: hue == null ? c.textBrand : (dark ? hue.darkFg : hue.lightFg))),
    );
  }

  Widget _blackened(AppColors c, bool dark) {
    final style = switch (size) {
      AvatarSize.small => AppText.labelSmall,
      AvatarSize.medium => AppText.labelMedium,
      AvatarSize.large => AppText.titleSmall,
    };
    final mark = size == AvatarSize.large ? 24.0 : (size == AvatarSize.small ? 16.0 : 18.0);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size.dimension,
          height: size.dimension,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Palette.navy950,
            // On a dark page the ink disc is close to the surface, so a line holds its edge.
            border: ring
                ? Border.all(color: c.bgSurface, width: 2)
                : dark
                ? Border.all(color: c.borderStrong)
                : null,
          ),
          child: initials == null
              ? AppGlyphIcon(AppIcons.user, size: size.dimension / 2, color: Palette.slate300, tintOpacity: 0)
              : Text(initials!, style: style.copyWith(color: Palette.white)),
        ),
        PositionedDirectional(top: -mark * 0.28, start: -mark * 0.28, child: WarningMark(size: mark)),
      ],
    );
  }
}

/// The red warning triangle of a blacklisted customer, on a disc of the surface colour so it stays whole on the corner
/// of an avatar or beside a name.
class WarningMark extends StatelessWidget {
  const WarningMark({super.key, this.size = 18, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.bgSurface, shape: BoxShape.circle),
      child: AppGlyphIcon(AppIcons.warning, size: size * 0.78, color: c.actionDanger, tintOpacity: 0, semanticLabel: semanticLabel),
    );
  }
}

/// Overlapping avatars with a "+N" overflow.
class AvatarStack extends StatelessWidget {
  const AvatarStack({super.key, required this.initials, this.max = 3, this.size = AvatarSize.small});

  final List<String> initials;
  final int max;
  final AvatarSize size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = initials.take(max).toList();
    final extra = initials.length - shown.length;
    final step = size.dimension * 0.7;
    final count = shown.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      width: size.dimension + step * (count - 1),
      height: size.dimension,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            PositionedDirectional(
              start: step * i,
              child: AppAvatar(initials: shown[i], size: size, ring: true),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: step * shown.length,
              child: Container(
                width: size.dimension,
                height: size.dimension,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.bgSubtle,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bgSurface, width: 2),
                ),
                child: Text('+$extra', style: AppText.labelSmall.copyWith(color: c.textSecondary)),
              ),
            ),
        ],
      ),
    );
  }
}
