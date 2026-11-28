import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_icons.dart';

enum AvatarSize {
  small(32),
  medium(40),
  large(56);

  const AvatarSize(this.dimension);
  final double dimension;
}

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.initials,
    this.image,
    this.size = AvatarSize.medium,
    this.ring = false,
  });

  /// One or two letters. Ignored when [image] is set.
  final String? initials;
  final ImageProvider? image;
  final AvatarSize size;

  /// Surface-coloured outline, used when avatars overlap.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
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
        color: hasImage || placeholder ? c.bgSubtle : c.bgAccentSubtle,
        image: hasImage ? DecorationImage(image: image!, fit: BoxFit.cover) : null,
        border: ring ? Border.all(color: c.bgSurface, width: 2) : null,
      ),
      child: hasImage
          ? null
          : placeholder
          ? Icon(AppIcons.user, size: size.dimension / 2, color: c.iconSecondary)
          : Text(initials!, style: style.copyWith(color: c.textBrand)),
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
