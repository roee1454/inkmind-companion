import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/app_glyph.dart';

/// An icon in a soft circle with a line of text: one item of the welcome list.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.text});

  final AppGlyph icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      spacing: Space.md,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
          child: AppGlyphIcon(icon, size: 20, color: c.textBrand),
        ),
        Expanded(child: Text(text, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
      ],
    );
  }
}
