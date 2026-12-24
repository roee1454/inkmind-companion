import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_desk.dart';
import 'app_icons.dart';
import 'format.dart';
import 'pressable.dart';
import 'app_glyph.dart';
import 'motion/ink_hover.dart';

/// Row of a list: leading (avatar), title and subtitle, trailing (chevron,
/// time, badge), hairline divider underneath.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.showDivider = true,
    this.unread = false,
    this.selected = false,
    this.dense = false,
    this.subtitleMaxLines = 1,
    this.subtitleStyle,
    this.titleTrailing,
  });

  final String title;
  final String? subtitle;

  /// A small mark right after the title (a badge); the title gives way to it when the row is narrow.
  final Widget? titleTrailing;

  /// Lines the subtitle may take before it is cut; 2 for a row whose subtitle explains why it matters.
  final int subtitleMaxLines;

  /// Laid over the subtitle's own style, for a line that says somebody is waited for.
  final TextStyle? subtitleStyle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool showDivider;

  /// Bold title and darker subtitle, for conversations with new messages.
  final bool unread;

  /// The row whose content is open beside the list (on a computer).
  final bool selected;

  /// A 48 px row for a pick list read with a mouse, such as the search palette. Without it a row is 72 px on a phone (a
  /// thumb's target) and 60 px on a computer, where a list shows more at once.
  final bool dense;

  double _height(BuildContext context) => dense ? 48 : (AppMotion.isWide(context) ? 60 : 72);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // On a card a row keeps off the edges and is rounded, and only the hairline between rows is left of its frame.
    final card = context.onCard;
    final row = Pressable(
      onTap: onTap,
      borderRadius: card ? Radii.inner : Radii.none,
      hoverTint: !InkHover.of(context),
      builder: (_, pressed) => InkHover(
        enabled: onTap != null,
        child: Container(
          color: pressed ? c.bgSubtle : selected ? c.bgAccentSubtle : card ? Colors.transparent : c.bgSurface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // A row whose subtitle may wrap grows with it; the usual height stays the least.
              ConstrainedBox(
                constraints: BoxConstraints.tightFor(height: subtitleMaxLines > 1 ? null : _height(context)).copyWith(minHeight: _height(context)),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: card ? Space.sm : Space.lg, vertical: subtitleMaxLines > 1 ? Space.sm : 0),
                  child: Row(
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: Space.md)],
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.labelLarge.copyWith(
                                      color: c.textPrimary,
                                      height: 1.375,
                                      fontWeight: unread ? FontWeight.w700 : null,
                                    ),
                                  ),
                                ),
                                if (titleTrailing != null) ...[const SizedBox(width: Space.sm), titleTrailing!],
                              ],
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: subtitleMaxLines,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.bodySmall.copyWith(
                                  color: unread ? c.textPrimary : c.textSecondary,
                                ).merge(subtitleStyle),
                              ),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[const SizedBox(width: Space.md), trailing!],
                      if (showChevron) ...[
                        const SizedBox(width: Space.sm),
                        AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
                      ],
                    ],
                  ),
                ),
              ),
              if (showDivider && !card) Container(height: 1, color: c.borderDefault),
            ],
          ),
        ),
      ),
    );
    if (!card) return row;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(borderRadius: Radii.circular(Radii.inner), child: row),
          if (showDivider) Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: selected ? Colors.transparent : c.borderHair),
        ],
      ),
    );
  }
}

/// Conversation row trailing: time above, unread counter below.
class ConversationTrailing extends StatelessWidget {
  const ConversationTrailing({super.key, required this.time, this.unreadCount});

  final String time;
  final int? unreadCount;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          time,
          style: AppText.caption.copyWith(color: unreadCount != null ? c.textBrand : c.textTertiary),
        ),
        const SizedBox(height: Space.xs),
        if (unreadCount != null) CountBadge(unreadCount!) else const SizedBox(height: 18),
      ],
    );
  }
}

/// "Label ........ value" line of a details card.
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({super.key, required this.label, this.value, this.valueWidget})
    : assert(value != null || valueWidget != null);

  final String label;
  final String? value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Text(label, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
          const SizedBox(width: Space.md),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child:
                  valueWidget ??
                  Text(value!, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled group of rows on a card, hairlines between the rows.
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = context.onCard;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: card ? 0 : Space.lg),
      decoration: card ? null : BoxDecoration(color: c.bgSurface, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.lg)),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[if (i > 0) Container(height: 1, color: card ? c.borderHair : c.borderDefault), rows[i]],
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: AppText.titleSmall.copyWith(color: context.onDesk ? c.textBrand : c.textPrimary)),
          ),
          if (actionLabel != null)
            Pressable(
              onTap: onAction,
              borderRadius: Radii.sm,
              builder: (_, _) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.xs),
                child: Text(actionLabel!, style: AppText.labelMedium.copyWith(color: c.textLink)),
              ),
            ),
        ],
      ),
    );
  }
}

enum AmountSize { small, large }

enum AmountStyle { normal, voided, refund, waived }

/// Money, whole units: big number, small symbol beside it.
class AmountDisplay extends StatelessWidget {
  const AmountDisplay(
    this.value, {
    super.key,
    this.size = AmountSize.large,
    this.style = AmountStyle.normal,
    this.symbol = '₪',
  });

  final int value;
  final AmountSize size;
  final AmountStyle style;
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final large = size == AmountSize.large;
    if (style == AmountStyle.waived) {
      return Text(
        'ללא חיוב',
        style: (large ? AppText.titleMedium : AppText.labelMedium).copyWith(color: c.textSecondary),
      );
    }
    final refund = style == AmountStyle.refund;
    final numberColor = refund
        ? c.textDanger
        : style == AmountStyle.voided
        ? c.textTertiary
        : c.textPrimary;
    final symbolColor = refund ? c.textDanger : c.textSecondary;
    final number = '${refund ? '−' : ''}${formatAmount(value)}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      textBaseline: TextBaseline.alphabetic,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            number,
            style: (large ? AppText.amountLargeNumber : AppText.amountSmallNumber).copyWith(
              color: numberColor,
              decoration: style == AmountStyle.voided ? TextDecoration.lineThrough : null,
              decorationColor: numberColor,
            ),
          ),
        ),
        SizedBox(width: large ? Space.xs : Space.xxs),
        Text(
          symbol,
          style: (large ? AppText.amountLargeSymbol : AppText.amountSmallSymbol).copyWith(
            color: symbolColor,
          ),
        ),
      ],
    );
  }
}
