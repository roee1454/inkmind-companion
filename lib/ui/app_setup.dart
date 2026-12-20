import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_icons.dart';
import 'pressable.dart';

/// Stages that come one after another, left to right in reading order: a numbered dot for each, joined by a line, the
/// stage's name under it. Stages before [current] are done (a check), [current] is filled, the rest wait. A [current]
/// past the last stage marks every stage done.
class StageStepper extends StatelessWidget {
  const StageStepper({super.key, required this.labels, required this.current});

  final List<String> labels;

  /// 1-based.
  final int current;

  static const double _dot = 30;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: current > labels.length
          ? 'כל השלבים הושלמו'
          : 'שלב $current מתוך ${labels.length}: ${labels[current - 1]}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  // The line through the dot: its first half joins the previous stage, its second half the next, green once
                  // the stage before that half is done.
                  Positioned(
                    top: _dot / 2 - 1,
                    left: 0,
                    right: 0,
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i == 0 ? null : (i < current ? c.textSuccess : c.borderDefault),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: i == labels.length - 1 ? null : (i + 1 < current ? c.textSuccess : c.borderDefault),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StageDot(
                    number: i + 1,
                    label: labels[i],
                    state: i + 1 < current ? _Stage.done : (i + 1 == current ? _Stage.current : _Stage.waiting),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

enum _Stage { done, current, waiting }

class _StageDot extends StatelessWidget {
  const _StageDot({required this.number, required this.label, required this.state});

  final int number;
  final String label;
  final _Stage state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg, Color text) = switch (state) {
      _Stage.done => (c.bgSuccessSubtle, c.textSuccess, c.textSuccess),
      _Stage.current => (c.actionPrimary, c.textOnPrimary, c.textPrimary),
      _Stage.waiting => (c.bgSubtle, c.textTertiary, c.textTertiary),
    };
    return Column(
      spacing: Space.xs,
      children: [
        Container(
          width: StageStepper._dot,
          height: StageStepper._dot,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: c.bgSurface, width: 2),
          ),
          child: state == _Stage.done
              ? Icon(AppIcons.check, size: Sizes.iconSm, color: fg)
              : Text('$number', style: AppText.labelMedium.copyWith(color: fg, height: 1)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.xxs),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.labelSmall.copyWith(color: text),
          ),
        ),
      ],
    );
  }
}

/// A slim tappable strip at the top of a page that says something about the whole studio and where to fix it. One line
/// of what is going on, one line of detail, and a chevron. [tone] picks its colour, as for a badge.
class SetupStrip extends StatelessWidget {
  const SetupStrip({
    super.key,
    required this.title,
    required this.detail,
    required this.onTap,
    this.icon = AppIcons.bot,
    this.tone = StatusTone.warning,
    this.onClose,
  });

  final String title;
  final String detail;
  final VoidCallback onTap;
  final IconData icon;
  final StatusTone tone;

  /// A close button at the end instead of the chevron, for a strip that can be put away.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = statusToneColors(c, tone);
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      semanticLabel: '$title. $detail',
      builder: (_, pressed) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.md, Space.sm, Space.sm, Space.sm),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: pressed ? fg : bg),
        ),
        child: Row(
          spacing: Space.md,
          children: [
            Icon(icon, color: fg, size: 22),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.labelLarge.copyWith(color: fg)),
                  Text(
                    detail,
                    style: AppText.bodySmall.copyWith(color: fg),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onClose != null)
              Pressable(
                onTap: onClose,
                borderRadius: Radii.full,
                semanticLabel: 'סגירה',
                builder: (_, _) => SizedBox(width: 40, height: 40, child: Icon(AppIcons.close, color: fg, size: 20)),
              )
            else
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Space.xs),
                child: Icon(AppIcons.forward, color: fg, size: 20),
              ),
          ],
        ),
      ),
    );
  }
}
