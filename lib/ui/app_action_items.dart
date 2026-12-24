import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_avatar.dart';
import 'app_button.dart';
import 'app_desk.dart';
import 'app_icons.dart';
import 'pressable.dart';
import 'app_glyph.dart';

/// The colour family of a mark. One more than [StatusTone]: brand, for a kind that is neither good nor bad news.
enum MarkTone { neutral, brand, info, success, warning, danger }

/// Background and foreground of a [MarkTone], from the semantic colours.
(Color, Color) markColors(AppColors c, MarkTone t) => switch (t) {
  MarkTone.neutral => (c.bgSubtle, c.textSecondary),
  MarkTone.brand => (c.bgSubtle, c.textBrand),
  MarkTone.info => (c.bgAccentSubtle, c.textLink),
  MarkTone.success => (c.bgSuccessSubtle, c.textSuccess),
  MarkTone.warning => (c.bgWarningSubtle, c.textWarning),
  MarkTone.danger => (c.bgDangerSubtle, c.textDanger),
};

/// A small round icon in a tone: what kind of thing a row is about. The colour lives only on this mark (and the row's
/// label), so a long list stays quiet and the eye still finds the kind.
class ToneMark extends StatelessWidget {
  const ToneMark({super.key, required this.icon, this.tone = MarkTone.neutral, this.size = 22, this.ring, this.square = false});

  final AppGlyph icon;
  final MarkTone tone;
  final double size;

  /// An outline in this colour, when the mark sits on an avatar or a filled strip.
  final Color? ring;

  /// A rounded square instead of a circle (the leading tile of [PendingActionBar]).
  final bool square;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = markColors(context.colors, tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? Radii.circular(Radii.sm) : null,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: AppGlyphIcon(icon, size: size * 0.55, color: fg),
    );
  }
}

/// An avatar with a [ToneMark] on its corner.
class MarkedAvatar extends StatelessWidget {
  const MarkedAvatar({super.key, required this.initials, required this.icon, this.tone = MarkTone.neutral, this.colorKey, this.blackened = false, this.size = AvatarSize.medium, this.ring});

  /// Null for a person without a name.
  final String? initials;
  final String? colorKey;
  final AppGlyph icon;
  final MarkTone tone;

  /// The customer is blacklisted: see [AppAvatar.blackened].
  final bool blackened;
  final AvatarSize size;

  /// The colour the mark is cut out of the avatar with, where it is not the ground it stands on (a chosen row).
  final Color? ring;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      AppAvatar(initials: initials, colorKey: colorKey, blackened: blackened, size: size),
      PositionedDirectional(
        bottom: -4,
        end: -6,
        child: ToneMark(
          icon: icon,
          tone: tone,
          size: size == AvatarSize.large ? 26 : 22,
          ring: ring ?? (context.onCard ? context.colors.bgSurface : context.colors.bgCanvas),
        ),
      ),
    ],
  );
}

/// A list row that asks for something: who, what is asked (in the tone of its kind), one line of facts, and the actions
/// that answer it. Tapping the row opens the whole item.
class ActionListRow extends StatelessWidget {
  const ActionListRow({
    super.key,
    required this.leading,
    required this.title,
    required this.label,
    this.labelTone = MarkTone.neutral,
    this.detail,
    this.meta,
    this.metaWarning = false,
    this.actions = const [],
    this.onTap,
    this.semanticLabel,
    this.titleTrailing,
  });

  final Widget leading;
  final String title;

  /// Right after the title, on its line (a badge about the person).
  final Widget? titleTrailing;

  /// What is asked, coloured by [labelTone].
  final String label;
  final MarkTone labelTone;

  /// One line of facts, cut with an ellipsis.
  final String? detail;

  /// At the far end of the title line (how long it has waited).
  final String? meta;

  /// [meta] in the warning colour: it has waited too long.
  final bool metaWarning;

  /// Small buttons under the text.
  final List<Widget> actions;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (_, tint) = markColors(c, labelTone);
    final tone = labelTone == MarkTone.neutral ? c.textPrimary : tint;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: semanticLabel ?? '$title, $label',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : null,
          border: Border(bottom: BorderSide(color: c.borderDefault)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.md,
          children: [
            leading,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: Space.sm,
                    children: [
                      Expanded(
                        child: Row(
                          spacing: Space.sm,
                          children: [
                            Flexible(
                              child: Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            ?titleTrailing,
                          ],
                        ),
                      ),
                      if (meta != null) Text(meta!, style: AppText.caption.copyWith(color: metaWarning ? c.textWarning : c.textTertiary)),
                    ],
                  ),
                  // On a phone one line under the name: the facts when there are any (the mark on the avatar and the
                  // button say what kind of thing it is), and otherwise what is asked.
                  if (!context.onPhone || (detail ?? '').isEmpty) Text(label, style: AppText.labelMedium.copyWith(color: tone)),
                  if ((detail ?? '').isNotEmpty)
                    Text(detail!, style: context.under.copyWith(color: c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: Space.sm),
                    Wrap(spacing: Space.sm, runSpacing: Space.sm, children: actions),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The loud way into a queue at the top of a list: how many wait, a line under it, the kinds as marks, and a chevron.
/// It is the one filled block on its screen, so it is used once, and only while something waits. In the computer's card
/// look, where the open item beside the list has the filled button, it is a plain tile led by [icon].
class AttentionStrip extends StatelessWidget {
  const AttentionStrip({super.key, required this.title, this.subtitle, this.marks = const [], this.icon, required this.onTap});

  /// Leads the tile on a computer.
  final AppGlyph? icon;

  final String title;
  final String? subtitle;

  /// Up to three (icon, tone) pairs.
  final List<(AppGlyph, MarkTone)> marks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (context.onDesk) return _desk(context);
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      semanticLabel: title,
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        decoration: BoxDecoration(
          color: pressed ? c.actionPrimaryPressed : c.actionPrimary,
          borderRadius: Radii.circular(Radii.lg),
        ),
        child: Row(
          spacing: Space.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.labelLarge.copyWith(color: c.textOnPrimary)),
                  if (subtitle != null) Text(subtitle!, style: (context.onPhone ? AppText.under : AppText.bodySmall).copyWith(color: c.textOnPrimary.withValues(alpha: context.onPhone ? 0.88 : 0.75))),
                ],
              ),
            ),
            if (marks.isNotEmpty)
              Row(
                spacing: Space.xs,
                children: [for (final m in marks.take(3)) ToneMark(icon: m.$1, tone: m.$2, size: 26, ring: c.actionPrimary)],
              ),
            AppGlyphIcon(AppIcons.forward, color: c.textOnPrimary),
          ],
        ),
      ),
    );
  }

  Widget _desk(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.inner,
      semanticLabel: title,
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 10),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : context.inset, borderRadius: Radii.circular(Radii.inner)),
        child: LayoutBuilder(
          builder: (_, box) => Row(
            spacing: Space.md,
            children: [
              if (icon != null)
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: c.bgAccentSubtle, borderRadius: Radii.circular(Radii.md)),
                  child: AppGlyphIcon(icon!, size: 20, color: c.textBrand),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                    if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              // A narrow list keeps the words and lets the kinds go.
              if (box.maxWidth >= 320) Row(spacing: 6, children: [for (final m in marks.take(3)) AppGlyphIcon(m.$1, size: 18, color: c.textBrand)]),
              AppGlyphIcon(AppIcons.forward, size: 18, color: c.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// One thing that waits, in a single line above a composer: a tile for its kind, what is asked and a fact, the primary
/// action, and an arrow that opens the rest. Tapping the line opens the rest too.
class PendingActionBar extends StatelessWidget {
  const PendingActionBar({
    super.key,
    required this.icon,
    this.tone = MarkTone.neutral,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    required this.onOpen,
  });

  final AppGlyph icon;
  final MarkTone tone;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onOpen,
      borderRadius: Radii.md,
      wash: true,
      semanticLabel: '$title. פתיחת הפרטים',
      builder: (_, pressed) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.sm, Space.xs, Space.sm),
        decoration: cardFrame(context, pressed: pressed, radius: Radii.md),
        child: Row(
          spacing: Space.sm,
          children: [
            ToneMark(icon: icon, tone: tone, size: 36, square: true),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.labelMedium.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if ((subtitle ?? '').isNotEmpty)
                    Text(subtitle!, style: context.meta.copyWith(color: c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (actionLabel != null) AppButton(label: actionLabel!, size: AppButtonSize.small, onPressed: onAction),
            AppIconButton(icon: AppIcons.chevronUp, onPressed: onOpen, semanticLabel: 'כל הפרטים והאפשרויות'),
          ],
        ),
      ),
    );
  }
}

/// Dots that say which of a few items shows, and move to one on tap.
class PagerDots extends StatelessWidget {
  const PagerDots({super.key, required this.count, required this.index, required this.onSelect});

  final int count;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var k = 0; k < count; k++)
          Pressable(
            onTap: () => onSelect(k),
            borderRadius: Radii.full,
            semanticLabel: '${k + 1} מתוך $count',
            builder: (_, _) => Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: AnimatedContainer(
                duration: AppMotion.tab,
                width: k == index ? 14 : 7,
                height: 7,
                decoration: BoxDecoration(color: k == index ? c.textBrand : c.borderStrong, borderRadius: Radii.circular(Radii.full)),
              ),
            ),
          ),
      ],
    );
  }
}
