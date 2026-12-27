import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_badge.dart';
import 'app_desk.dart';
import 'app_icons.dart';
import 'app_phone.dart';
import 'format.dart';
import 'pressable.dart';
import 'app_glyph.dart';
import 'motion/ink_hover.dart';

/// Rows under it start and end where the text around them does, instead of keeping off a card's edges with a rounded frame
/// of their own: a list inside a form, whose column already keeps its distance. Only the computer's card look has this.
class FlushRows extends InheritedWidget {
  const FlushRows({super.key, required super.child});

  static bool of(BuildContext context) => (context.onCard || context.onPhone) && context.dependOnInheritedWidgetOfExactType<FlushRows>() != null;

  @override
  bool updateShouldNotify(FlushRows old) => false;
}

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
    this.closesGroup = false,
    this.unread = false,
    this.selected = false,
    this.dense = false,
    this.subtitleMaxLines = 1,
    this.subtitleStyle,
    this.titleTrailing,
    this.meta,
    this.subtitleLead,
    this.deskHeight = 60,
    this.subtitleLtr = false,
    this.muted = false,
  });

  final String title;
  final String? subtitle;

  /// At the far end of the title's own line (how long it waits), so that the subtitle runs the whole width under it.
  final Widget? meta;

  /// The first words of the subtitle, in a style of their own over its style: what is asked, before the facts.
  final TextSpan? subtitleLead;

  /// The subtitle is Latin (an e-mail address): one that is too long is cut at its own end.
  final bool subtitleLtr;

  /// Something switched off: its name steps back.
  final bool muted;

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

  /// The last row of a group at the top of the list (the pinned ones): a heavier line under it, from side to side.
  final bool closesGroup;

  /// Bold title and darker subtitle, for conversations with new messages.
  final bool unread;

  /// The row whose content is open beside the list (on a computer).
  final bool selected;

  /// A 48 px row for a pick list read with a mouse, such as the search palette. Without it a row is 72 px on a phone (a
  /// thumb's target; 60 px when it is only a name) and 60 px on a computer, where a list shows more at once.
  final bool dense;

  /// The row's height on a computer, for a list under headings that would otherwise not show its groups at once.
  final double deskHeight;

  double _height(BuildContext context) => dense ? 48 : AppMotion.isWide(context) ? deskHeight : subtitle == null && subtitleLead == null ? 60 : 72;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // On a card a row keeps off the edges and is rounded, and only the hairline between rows is left of its frame.
    final card = context.onCard;
    // In a form it has no frame to light up, so its name takes the link colour under the mouse.
    final flush = FlushRows.of(context);
    if (flush) return HoverLit(enabled: onTap != null, builder: (context, lit) => _row(context, c, card: card, flush: true, lit: lit));
    return _row(context, c, card: card);
  }

  Widget _row(BuildContext context, AppColors c, {required bool card, bool flush = false, bool lit = false}) {
    final phone = context.onPhone;
    final under = context.under.copyWith(color: unread ? c.textPrimary : c.textSecondary).merge(subtitleStyle);
    final name = Row(
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.labelLarge.copyWith(
              color: lit ? c.textLink : muted ? c.textTertiary : c.textPrimary,
              height: 1.375,
              fontWeight: unread ? FontWeight.w700 : null,
            ),
          ),
        ),
        if (titleTrailing != null) ...[const SizedBox(width: Space.sm), titleTrailing!],
      ],
    );
    final row = Pressable(
      onTap: onTap,
      borderRadius: flush ? Radii.sm : card ? Radii.inner : Radii.none,
      hoverTint: !flush && !InkHover.of(context),
      motion: flush ? PressMotion.none : PressMotion.spring,
      builder: (_, pressed) => InkHover(
        enabled: onTap != null && !flush,
        child: Container(
          color: flush ? Colors.transparent : pressed ? c.bgSubtle : selected ? c.bgAccentSubtle : card || phone ? Colors.transparent : c.bgSurface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // A row whose subtitle may wrap grows with it; the usual height stays the least.
              ConstrainedBox(
                constraints: BoxConstraints.tightFor(height: subtitleMaxLines > 1 ? null : _height(context)).copyWith(minHeight: _height(context)),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: flush ? 0 : card ? Space.sm : Space.lg, vertical: subtitleMaxLines > 1 ? Space.sm : 0),
                  child: Row(
                    children: [
                      if (leading != null) ...[leading!, const SizedBox(width: Space.md)],
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (meta == null)
                              name
                            else
                              Row(children: [Expanded(child: name), const SizedBox(width: Space.sm), meta!]),
                            if (subtitleLead != null)
                              Text.rich(TextSpan(children: [subtitleLead!, TextSpan(text: subtitle)]), maxLines: subtitleMaxLines, overflow: TextOverflow.ellipsis, style: under)
                            else if (subtitle != null)
                              Text(subtitle!, textDirection: subtitleLtr ? TextDirection.ltr : null, maxLines: subtitleMaxLines, overflow: TextOverflow.ellipsis, style: under),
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
              if (showDivider && (!card || flush))
                closesGroup
                    // As high as the others in all, so that every row of the list is.
                    ? SizedBox(
                        height: 1,
                        child: OverflowBox(alignment: Alignment.bottomCenter, minHeight: 2, maxHeight: 2, child: ColoredBox(color: c.borderStrong, child: const SizedBox.expand())),
                      )
                    : Container(height: 1, margin: phone && !flush ? const EdgeInsets.symmetric(horizontal: Space.lg) : null, color: flush && !phone ? c.borderHair : c.borderDefault),
            ],
          ),
        ),
      ),
    );
    if (!card || flush) return row;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(borderRadius: Radii.circular(Radii.inner), child: row),
          if (showDivider) Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: closesGroup ? c.borderStrong : selected ? Colors.transparent : c.borderHair),
        ],
      ),
    );
  }
}

/// The frame of a list row on a computer's card, for a row whose content [AppListRow] cannot hold: off the card's edges,
/// rounded, tinted while it is the open one, and a hairline under it.
class DeskListRow extends StatelessWidget {
  const DeskListRow({super.key, required this.child, this.onTap, this.selected = false, this.showDivider = true, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;

  /// The hairline under it, for every row but the last of a card.
  final bool showDivider;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: onTap,
            // A row that opens nothing is only read.
            isButton: onTap != null,
            borderRadius: Radii.inner,
            motion: PressMotion.none,
            semanticLabel: semanticLabel,
            builder: (_, pressed) => Container(
              padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? c.bgAccentSubtle : pressed ? c.bgSubtle : Colors.transparent,
                borderRadius: Radii.circular(Radii.inner),
              ),
              child: child,
            ),
          ),
          if (showDivider) Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: selected ? Colors.transparent : c.borderHair),
        ],
      ),
    );
  }
}

/// Tells [builder] whether the mouse is over what it draws, for a target that says so with its words and not with a tint.
class HoverLit extends StatefulWidget {
  const HoverLit({super.key, required this.builder, this.enabled = true});

  final Widget Function(BuildContext context, bool lit) builder;
  final bool enabled;

  @override
  State<HoverLit> createState() => _HoverLitState();
}

class _HoverLitState extends State<HoverLit> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: widget.builder(context, _over && widget.enabled),
  );
}

/// Conversation row trailing: the time above, and under it what is marked on the conversation: pinned, muted, and how
/// many messages wait to be read, or a dot when it was marked as unread by hand.
class ConversationTrailing extends StatelessWidget {
  const ConversationTrailing({super.key, required this.time, this.unreadCount, this.unread = false, this.pinned = false, this.muted = false});

  final String time;
  final int? unreadCount;
  final bool unread;
  final bool pinned;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, waits = unreadCount != null || unread;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          time,
          style: context.meta.copyWith(color: waits ? c.textBrand : c.textTertiary),
        ),
        const SizedBox(height: Space.xs),
        SizedBox(
          height: 18,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (pinned) AppGlyphIcon(AppIcons.pin, size: 16, color: c.iconSecondary, semanticLabel: 'מוצמדת'),
              if (muted) AppGlyphIcon(AppIcons.bellOff, size: 16, color: c.iconSecondary, semanticLabel: 'מושתקת'),
              if (unreadCount != null)
                CountBadge(unreadCount!)
              else if (unread)
                Semantics(
                  label: 'סומנה כלא נקראה',
                  child: Container(width: 12, height: 12, decoration: BoxDecoration(color: c.actionDanger, shape: BoxShape.circle)),
                ),
            ],
          ),
        ),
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
      padding: EdgeInsets.symmetric(horizontal: card || context.onPhone ? 0 : Space.lg),
      decoration: card || context.onPhone ? null : BoxDecoration(color: c.bgSurface, border: Border.all(color: c.borderDefault), borderRadius: Radii.circular(Radii.lg)),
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
            child: Text(title, style: AppText.titleSmall.copyWith(color: context.onDesk || context.onPhone ? c.textBrand : c.textPrimary)),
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

/// [deducted] is money that comes off a sum, such as a deposit off the final price.
enum AmountStyle { normal, voided, refund, deducted, waived }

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
    final number = '${refund || style == AmountStyle.deducted ? '−' : ''}${formatAmount(value)}';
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
