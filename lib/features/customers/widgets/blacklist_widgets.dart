import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart' show ltrRange;
import '../data/customer_models.dart';
import '../logic/customer_format.dart';
import '../modals/blacklist_modals.dart';
import '../state/customers_state.dart';

/// A customer's avatar anywhere in the app. It is inked black with a warning mark while the customer is on the
/// studio's blacklist, so the warning travels with the customer to every list, card and sheet.
class CustomerAvatar extends ConsumerWidget {
  const CustomerAvatar({super.key, required this.customerId, this.initials, this.size = AvatarSize.medium, this.blacklisted = false});

  final String? customerId;
  final String? initials;
  final AvatarSize size;

  /// What the row already knows from the server (an inbox row, a decision card). The list of marks is asked as well,
  /// so a mark set a moment ago shows before the row itself is loaded again.
  final bool blacklisted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = customerId;
    final marked = blacklisted || (id != null && ref.watch(blacklistOfProvider(id)) != null);
    return Semantics(
      label: marked ? 'לקוח מושחר' : null,
      child: AppAvatar(initials: initials, colorKey: id, size: size, blackened: marked),
    );
  }
}

/// "מושחר" beside a name.
class BlacklistBadge extends StatelessWidget {
  const BlacklistBadge({super.key});

  @override
  Widget build(BuildContext context) => const StatusBadge(label: 'מושחר', tone: StatusTone.danger, icon: AppIcons.warning);
}

/// A row of the blacklist tab: who, what happened (with the note, up to two lines), who marked and when. Every row there
/// is marked, so it spells the mark out instead of repeating the badge.
class BlacklistedCustomerRow extends StatelessWidget {
  const BlacklistedCustomerRow({super.key, required this.customer, required this.mark, required this.onTap, this.selected = false});

  final Customer customer;
  final CustomerBlacklist mark;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final since = mark.since;
    final detail = mark.detail;
    final who = mark.byBot ? 'הבוט' : (mark.staffName ?? '');
    if (context.onCard) return _desk(context, who: who);
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.none,
      semanticLabel: '${customer.displayName}, לקוח מושחר, ${mark.headline}',
      builder: (_, pressed) => Container(
        constraints: BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        decoration: BoxDecoration(
          color: selected ? c.bgAccentSubtle : (pressed ? c.bgSubtle : c.bgSurface),
          border: Border(top: BorderSide(color: c.borderDefault)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(initials: customer.hasName ? initialsOf(customer.displayName) : null, colorKey: customer.id, blackened: true),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: customer.hasName ? null : TextDirection.ltr,
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  if (!mark.inOwnWords) Text(mark.headline, style: AppText.labelMedium.copyWith(color: c.textDanger)),
                  if (mark.inOwnWords || detail != null)
                    Text(
                      detail ?? mark.headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.under.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (since != null) Text(dateText(since), style: context.meta.copyWith(color: c.textTertiary)),
                if (who.isNotEmpty) Text(who, style: context.meta.copyWith(color: c.textTertiary)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _desk(BuildContext context, {required String who}) {
    final c = context.colors;
    final since = mark.since;
    final note = mark.inOwnWords ? mark.headline : mark.detail;
    Widget small(String s) => Text(s, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textSecondary));
    return DeskListRow(
      onTap: onTap,
      selected: selected,
      semanticLabel: '${customer.displayName}, לקוח מושחר, ${mark.headline}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(initials: customer.hasName ? initialsOf(customer.displayName) : null, colorKey: customer.id, blackened: true),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  customer.hasName ? customer.displayName : ltrRange(phoneDisplay(customer.phone)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelLarge.copyWith(color: c.textPrimary),
                ),
                if (!mark.inOwnWords) Text(mark.headline, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                if (note != null) Text(note, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 84),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 2,
              children: [if (since != null) small(dateText(since)), if (who.isNotEmpty) small(who)],
            ),
          ),
        ],
      ),
    );
  }
}

/// The warning of a blacklisted customer where staff are about to decide something about them (a conversation, a
/// decision card, an appointment): what happened, and the way to the whole mark. Nothing for a customer not on the list.
class BlacklistNotice extends ConsumerWidget {
  const BlacklistNotice({super.key, required this.customerId, required this.customerName, this.known, this.flagged = false, this.padding = EdgeInsets.zero});

  final String customerId;
  final String customerName;

  /// The mark as the surface already has it (a decision card), shown until the list of marks has it too.
  final CustomerBlacklist? known;

  /// The surface knows only that the customer is marked (an inbox row): the warning shows even before, or without,
  /// the list of marks, and the details sheet loads the rest.
  final bool flagged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mark = ref.watch(blacklistOfProvider(customerId)) ?? known;
    if (mark == null && !flagged) return const SizedBox.shrink();
    return Padding(
      padding: padding,
      child: AppBanner(
        tone: FeedbackTone.danger,
        icon: AppIcons.warning,
        title: 'לקוח מושחר',
        message: mark?.brief ?? 'הסיבה בפרטי הסימון',
        actionLabel: 'פרטים',
        quiet: true,
        onAction: () => showBlacklistDetails(context, ref, customerId: customerId, customerName: customerName, known: mark),
      ),
    );
  }
}

/// The same warning in one line, on a computer: before the first line of a conversation or a decision is read, who it is
/// about.
class BlacklistLine extends ConsumerWidget {
  const BlacklistLine({super.key, required this.customerId, required this.customerName, this.known});

  final String customerId;
  final String customerName;

  /// The mark as the surface already has it, shown until the list of marks has it too.
  final CustomerBlacklist? known;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mark = ref.watch(blacklistOfProvider(customerId)) ?? known;
    final ink = AppText.bodySmall.copyWith(color: c.textDanger);
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: c.bgDangerSubtle, borderRadius: Radii.circular(Radii.inner)),
      child: Row(
        spacing: 10,
        children: [
          AppGlyphIcon(AppIcons.warning, size: 18, color: c.textDanger),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'לקוח מושחר',
                style: const TextStyle(fontWeight: FontWeight.w600),
                children: [
                  TextSpan(
                    text: ' · ${mark?.brief ?? 'הסיבה בפרטי הסימון'}',
                    style: const TextStyle(fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ink,
            ),
          ),
          AppLinkText('פרטים', onTap: () => showBlacklistDetails(context, ref, customerId: customerId, customerName: customerName, known: mark)),
        ],
      ),
    );
  }
}

/// The whole mark on the customer's card: what happened, who marked and when, and the ways to change it or take it off.
class BlacklistBlock extends ConsumerWidget {
  const BlacklistBlock({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mark = customer.blacklist;
    if (mark == null) return const SizedBox.shrink();
    if (context.onCard) return _desk(context, ref, mark);
    final detail = mark.detail;
    return Container(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.sm),
      decoration: BoxDecoration(color: c.bgDangerSubtle, borderRadius: Radii.circular(Radii.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppGlyphIcon(AppIcons.warning, size: 20, color: c.textDanger),
              const SizedBox(width: Space.sm),
              Expanded(child: Text('לקוח מושחר', style: AppText.titleSmall.copyWith(color: c.textPrimary))),
            ],
          ),
          const SizedBox(height: Space.sm),
          // A fixed reason is a heading; what staff wrote in their own words reads as a sentence.
          Text(mark.headline, style: (mark.inOwnWords ? AppText.bodyMedium : AppText.labelLarge).copyWith(color: c.textPrimary)),
          if (detail != null) ...[
            const SizedBox(height: Space.xs),
            Text(detail, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
          ],
          const SizedBox(height: Space.sm),
          // On the red tint grey text goes muddy: the quiet lines are the text colour, thinned.
          Text(blacklistByLine(mark), style: context.meta.copyWith(color: c.textPrimary.withValues(alpha: 0.72))),
          if (!context.onPhone) Text('הלקוח ממשיך לקבל שירות כרגיל. הסימון הוא אזהרה לצוות.', style: AppText.caption.copyWith(color: c.textPrimary.withValues(alpha: 0.72))),
          const SizedBox(height: Space.xs),
          // Large text puts the two one under the other.
          Wrap(
            spacing: Space.sm,
            children: [
              AppButton(
                // The card has its own "עריכה", of the customer: this one says what it edits.
                label: 'עריכת הסימון',
                icon: AppIcons.edit,
                style: AppButtonStyle.tertiary,
                size: AppButtonSize.small,
                onPressed: () => showBlacklistSheet(context, customerId: customer.id, current: mark),
              ),
              AppButton(
                label: 'הסרה מהרשימה',
                style: AppButtonStyle.tertiary,
                size: AppButtonSize.small,
                onPressed: () => confirmUnblacklist(context, ref, customerId: customer.id, customerName: customer.displayName),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Across the top of the record: the customer's badge in the head already says that they are marked, so here it is what
  /// happened, and what can be done with the mark at the end of the row (under the words in a narrow page).
  Widget _desk(BuildContext context, WidgetRef ref, CustomerBlacklist mark) {
    final c = context.colors;
    final detail = mark.detail;
    final quiet = AppText.caption.copyWith(color: c.textPrimary.withValues(alpha: 0.78));
    final words = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppGlyphIcon(AppIcons.warning, size: 22, color: c.textDanger),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.xxs,
            children: [
              Text(mark.headline, style: (mark.inOwnWords ? AppText.bodyMedium : AppText.labelLarge).copyWith(color: mark.inOwnWords ? c.textPrimary : c.textDanger)),
              if (detail != null) Text(detail, style: AppText.bodySmall.copyWith(color: c.textPrimary)),
              const SizedBox(height: Space.xxs),
              Text(blacklistByLine(mark), style: quiet),
              Text('הלקוח ממשיך לקבל שירות כרגיל. הסימון הוא אזהרה לצוות.', style: quiet),
            ],
          ),
        ),
      ],
    );
    final edit = AppButton(
      label: 'עריכת הסימון',
      style: AppButtonStyle.secondary,
      size: AppButtonSize.small,
      onPressed: () => showBlacklistSheet(context, customerId: customer.id, current: mark),
    );
    final remove = AppButton(
      label: 'הסרה מהרשימה',
      style: AppButtonStyle.tertiary,
      size: AppButtonSize.small,
      onPressed: () => confirmUnblacklist(context, ref, customerId: customer.id, customerName: customer.displayName),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
      decoration: BoxDecoration(color: c.bgDangerSubtle, borderRadius: Radii.circular(Radii.inner)),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 480
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.md,
                children: [words, Wrap(spacing: Space.xs, runSpacing: Space.xs, children: [edit, remove])],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Expanded(child: words), const SizedBox(width: Space.lg), Column(spacing: Space.xs, children: [edit, remove])],
              ),
      ),
    );
  }
}
