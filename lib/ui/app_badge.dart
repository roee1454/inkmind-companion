import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_glyph.dart';

enum StatusTone { neutral, info, success, warning, danger }

/// The background and the text colour of [tone], shared by every mark of a status (a badge, a tab's dot).
(Color, Color) statusToneColors(AppColors c, StatusTone tone) => switch (tone) {
  StatusTone.neutral => (c.bgSubtle, c.textSecondary),
  StatusTone.info => (c.bgAccentSubtle, c.textLink),
  StatusTone.success => (c.bgSuccessSubtle, c.textSuccess),
  StatusTone.warning => (c.bgWarningSubtle, c.textWarning),
  StatusTone.danger => (c.bgDangerSubtle, c.textDanger),
};

/// Small coloured pill with the state of something (appointment, payment).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.tone = StatusTone.neutral, this.dot = true, this.icon, this.onTint = false});

  final String label;
  final StatusTone tone;
  final bool dot;

  /// A glyph in place of the dot, for a state with a sign of its own (the warning of a blacklisted customer).
  final AppGlyph? icon;

  /// On a row that is tinted itself (the open one), where the pill's own tint would be lost: it is the surface's colour.
  final bool onTint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = statusToneColors(c, tone);
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: onTint ? c.bgSurface : bg, borderRadius: Radii.circular(Radii.full)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            AppGlyphIcon(icon!, size: 14, color: fg, tintOpacity: 0),
            const SizedBox(width: 4),
          ] else if (dot) ...[
            Container(width: 6, height: 6, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
            const SizedBox(width: 6),
          ],
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelSmall.copyWith(color: fg))),
        ],
      ),
    );
  }
}

/// Red unread counter.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, this.quiet = false});

  final int count;

  /// Grey instead of red: a number that says how many there are and calls nobody.
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: quiet ? c.bgSubtle : c.actionDanger, borderRadius: Radii.circular(Radii.full)),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppText.badgeCount.copyWith(color: quiet ? c.textSecondary : c.textOnDanger, height: 1),
      ),
    );
  }
}
