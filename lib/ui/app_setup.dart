import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_badge.dart';
import 'app_desk.dart';
import 'app_icons.dart';
import 'pressable.dart';
import 'app_glyph.dart';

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
              ? AppGlyphIcon(AppIcons.check, size: Sizes.iconSm, color: fg)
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

/// A slim line under a page's top bar that says something about the whole studio and where to fix it: an icon, what is
/// going on and its detail on one line, and the way there. Full width and quiet, in the secondary tone by default, so it
/// reads as part of the page rather than an alarm. In the computer's card look it is a rounded bar of its own, with the
/// detail on a second line. [onClose] puts a close button in place of the way there.
class SetupStrip extends StatelessWidget {
  const SetupStrip({
    super.key,
    required this.title,
    required this.detail,
    required this.onTap,
    this.icon = AppIcons.bot,
    this.tone = StatusTone.info,
    this.actionLabel = 'להגדרות',
    this.onClose,
  });

  final String title;
  final String detail;
  final VoidCallback onTap;
  final AppGlyph icon;
  final StatusTone tone;
  final String actionLabel;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color bg, Color fg) = statusToneColors(c, tone);
    final desk = context.onDesk;
    final titleStyle = AppText.labelMedium.copyWith(color: c.textPrimary), detailStyle = context.under.copyWith(color: c.textSecondary);
    return Pressable(
      onTap: onTap,
      borderRadius: desk ? Radii.lg : Radii.none,
      semanticLabel: '$title. $detail',
      builder: (_, pressed) => Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: desk
            ? const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.md, Space.md, Space.md)
            : const EdgeInsetsDirectional.fromSTEB(Space.lg, Space.xs, Space.md, Space.xs),
        decoration: BoxDecoration(
          color: pressed ? Color.alphaBlend(fg.withValues(alpha: 0.08), bg) : bg,
          borderRadius: desk ? Radii.circular(Radii.lg) : null,
          border: desk ? null : Border(bottom: BorderSide(color: c.borderDefault)),
        ),
        child: Row(
          spacing: desk ? Space.md : Space.sm,
          children: [
            AppGlyphIcon(icon, color: desk ? c.textBrand : fg, size: desk ? 22 : 18),
            Expanded(
              child: desk
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle),
                        Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: detailStyle),
                      ],
                    )
                  : Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: title, style: titleStyle),
                          TextSpan(text: '  ·  $detail', style: detailStyle),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            if (onClose != null)
              Pressable(
                onTap: onClose,
                borderRadius: Radii.full,
                semanticLabel: 'סגירה',
                builder: (_, _) => SizedBox(width: 36, height: 36, child: AppGlyphIcon(AppIcons.close, color: c.iconSecondary, size: 18)),
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel, style: AppText.labelMedium.copyWith(color: fg)),
                  AppGlyphIcon(AppIcons.forward, color: fg, size: 18),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
