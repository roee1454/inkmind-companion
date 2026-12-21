import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/app_glyph.dart';

enum StatusIconTone { accent, success, warning, danger }

/// The round icon above a "something happened" message (mail sent, link expired).
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.icon, this.tone = StatusIconTone.accent});

  final AppGlyph icon;
  final StatusIconTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = switch (tone) {
      StatusIconTone.accent => (c.bgAccentSubtle, c.textBrand),
      StatusIconTone.success => (c.bgSuccessSubtle, c.textSuccess),
      StatusIconTone.warning => (c.bgWarningSubtle, c.textWarning),
      StatusIconTone.danger => (c.bgDangerSubtle, c.textDanger),
    };
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: AppGlyphIcon(icon, size: 36, color: fg),
    );
  }
}
