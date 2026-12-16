import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SettingsCard;
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../modals/bot_card_modals.dart';

/// One decision the bot waits for: who, what, and the buttons the server offers for it.
class BotCardTile extends ConsumerWidget {
  const BotCardTile({super.key, required this.card, required this.now, required this.notify});

  final BotCard card;
  final DateTime now;
  final BotCardNotify notify;

  /// The action that moves the card forward; the rest are shown quieter.
  static BotCardAction primaryOf(BotCardKind k) => switch (k) {
    BotCardKind.estimate => BotCardAction.estimate,
    BotCardKind.approval => BotCardAction.approve,
    BotCardKind.proof => BotCardAction.verify,
    BotCardKind.healthForm => BotCardAction.approve,
    BotCardKind.settlement => BotCardAction.credit,
  };

  static StatusTone toneOf(BotCard card) => card.flagged == true
      ? StatusTone.danger
      : switch (card.kind) {
          BotCardKind.estimate => StatusTone.info,
          BotCardKind.approval => StatusTone.warning,
          BotCardKind.proof => StatusTone.warning,
          BotCardKind.healthForm => StatusTone.warning,
          BotCardKind.settlement => StatusTone.warning,
        };

  Future<void> _act(BuildContext context, WidgetRef ref, BotCardAction a) async {
    switch (a) {
      case BotCardAction.estimate:
        await showEstimateSheet(context, card: card, notify: notify);
      case BotCardAction.proposeSlot:
        await showProposeSlotSheet(context, card: card, notify: notify);
      case BotCardAction.reject when card.kind == BotCardKind.approval:
        await showRejectSheet(context, card: card, notify: notify);
      default:
        await runSimpleAction(context, ref, card, a, notify);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final d = card.details;
    final primary = primaryOf(card.kind);
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => context.push('${Paths.customers}/${card.customerId}'),
                  semanticLabel: 'פתיחת הלקוח',
                  builder: (_, _) => Text(
                    [card.customerName ?? 'לקוח ללא שם', if (card.participant != null) 'בשביל ${card.participant}'].join(' · '),
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: Space.sm),
              StatusBadge(label: botCardKindLabel(card.kind), tone: toneOf(card), dot: false),
            ],
          ),
          Text('${botCardQuestion(card.kind)} · ${botCardSince(card.since, now)}', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          if (card.flagged == true) const AppBanner(message: 'בהצהרה יש תשובה שדורשת תשומת לב לפני שמקבלים את הלקוח.', tone: FeedbackTone.warning),
          if (card.kind == BotCardKind.estimate || card.kind == BotCardKind.approval || card.kind == BotCardKind.settlement) ..._appointmentFacts(c),
          if (card.kind == BotCardKind.settlement && card.amount != null)
            Text('מקדמה: ₪${formatAmount(card.amount!)}', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
          if (d != null && card.kind == BotCardKind.estimate) _Details(details: d),
          if (card.kind == BotCardKind.proof) _Proof(card: card),
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final a in _ordered(primary))
                AppButton(
                  label: botCardActionLabel(a, card.kind),
                  size: AppButtonSize.small,
                  style: a == primary
                      ? AppButtonStyle.primary
                      : (a == BotCardAction.decline || a == BotCardAction.reject || a == BotCardAction.forfeit)
                      ? AppButtonStyle.danger
                      : AppButtonStyle.secondary,
                  onPressed: () => _act(context, ref, a),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<BotCardAction> _ordered(BotCardAction primary) => [
    if (card.actions.contains(primary)) primary,
    for (final a in card.actions)
      if (a != primary) a,
  ];

  List<Widget> _appointmentFacts(AppColors c) {
    final parts = [
      botAppointmentKindLabel(card.appointmentKind),
      if (card.artistName != null) 'עם ${card.artistName}',
      if (card.start != null) botSlotLabel(card.start!),
    ];
    return [Text(parts.join(' · '), style: AppText.bodyMedium.copyWith(color: c.textPrimary))];
  }
}

/// What the customer described: the piece, where, how big, and the reference pictures they sent.
class _Details extends StatelessWidget {
  const _Details({required this.details});

  final BotCardDetails details;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <(String, String)>[
      if ((details.description ?? '').isNotEmpty) ('הרעיון', details.description!),
      if ((details.placement ?? '').isNotEmpty) ('מיקום', details.placement!),
      if (botSizeLabel(details.size).isNotEmpty) ('גודל', botSizeLabel(details.size)),
      if (details.references.isNotEmpty) ('תמונות השראה', '${details.references.length}'),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.xs,
        children: [
          for (final r in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 96, child: Text(r.$1, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
                Expanded(child: Text(r.$2, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
              ],
            ),
        ],
      ),
    );
  }
}

/// A deposit proof: how much the customer says they paid and the receipt picture.
class _Proof extends ConsumerWidget {
  const _Proof({required this.card});

  final BotCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final url = card.receiptUrl;
    final web = url != null && url.startsWith('http');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        if (card.amount != null) Text('סכום המקדמה: ₪${formatAmount(card.amount!)}', style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
        if (url == null)
          Text('לא צורפה תמונה של האישור.', style: AppText.bodySmall.copyWith(color: c.textSecondary))
        else
          Pressable(
            onTap: web ? () => ref.read(urlOpenerProvider).open(Uri.parse(url)) : null,
            semanticLabel: 'פתיחת האישור',
            builder: (_, _) => Container(
              height: 180,
              decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
              clipBehavior: Clip.antiAlias,
              child: web
                  ? Image.network(url, fit: BoxFit.contain, errorBuilder: (_, _, _) => Center(child: Icon(AppIcons.fileText, size: 48, color: c.iconSecondary)))
                  : Center(child: Icon(AppIcons.fileText, size: 48, color: c.iconSecondary)),
            ),
          ),
      ],
    );
  }
}
