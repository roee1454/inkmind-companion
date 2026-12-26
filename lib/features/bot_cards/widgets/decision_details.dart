import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart' show duration;
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../modals/card_actions.dart' show orderedActions;
import 'card_references.dart';
import 'decision_mark.dart';

/// The facts of a card as label and value.
List<(String, String)> factsOf(BotCard card) {
  final d = card.details;
  return [
    if (card.kind == BotCardKind.estimate) ...[
      if ((d?.description ?? '').isNotEmpty) ('הרעיון', d!.description!),
      if ((d?.placement ?? '').isNotEmpty) ('מיקום', d!.placement!),
      if (botSizeLabel(d?.size).isNotEmpty) ('גודל', botSizeLabel(d?.size)),
      // The pictures themselves show; a count only when they cannot be shown (sent before files were kept).
      if (card.referenceImages.isEmpty && (d?.references.length ?? 0) > 0) ('תמונות השראה', '${d!.references.length}'),
    ],
    if (card.amount != null) (card.kind == BotCardKind.proof ? 'סכום ששולם' : 'מקדמה', '₪${formatAmount(card.amount!)}'),
    if (card.kind == BotCardKind.approval || card.kind == BotCardKind.settlement || card.kind == BotCardKind.arrival) ('סוג', botAppointmentKindLabel(card.appointmentKind)),
    if (card.artistName != null) ('מקעקע/ת', card.artistName!),
    if (card.start != null) (card.kind == BotCardKind.approval ? 'המועד שנבחר' : 'התור', botSlotLabel(card.start!)),
    if (card.kind == BotCardKind.approval)
      if (card.estimate case final e?) ...[
        ('משך', duration(e.durationMinutes)),
        if (e.priceMin case final low?) ('מחיר', botPriceLabel(low, e.priceMax ?? low)),
        ('מקדמה', e.deposit == 0 ? 'בלי מקדמה' : '₪${formatAmount(e.deposit)}'),
      ],
  ];
}

bool isBlacklisted(WidgetRef ref, Decision d) =>
    d.card?.customerBlacklist != null || (d.chat?.customerBlacklisted ?? false) || ref.watch(blacklistOfProvider(d.customerId)) != null;

/// Who waits, for what and how long, at the head of an open decision on a computer, with the ways to their records.
class DecisionHead extends ConsumerWidget {
  const DecisionHead({super.key, required this.decision, this.onChat, this.onCustomer, this.onClose});

  final Decision decision;
  final VoidCallback? onChat;
  final VoidCallback? onCustomer;

  /// In a dialog.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final d = decision;
    final now = DateTime.now();
    final blacklisted = isBlacklisted(ref, d);
    final links = [
      if (onChat != null) AppLinkText('פתיחת השיחה', icon: AppIcons.chat, onTap: onChat),
      if (onCustomer != null) AppLinkText('כרטיס הלקוח', icon: AppIcons.user, onTap: onCustomer),
    ];
    return LayoutBuilder(
      builder: (_, box) {
        // Beside the name only while the name keeps a readable width.
        final under = links.isNotEmpty && box.maxWidth < (onClose == null ? 540 : 400) + (blacklisted ? 90 : 0);
        return Row(
          crossAxisAlignment: under ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            // Room for the marks on its corners.
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 4, end: 6, bottom: 4),
              child: deskDecisionAvatar(d, blackened: blacklisted, large: true),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Flexible(
                        child: Semantics(
                          header: true,
                          child: Text(
                            d.customerName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textDirection: wordsDirection(d.customerName),
                            style: AppText.titleLarge.copyWith(color: c.textBrand, height: 1.2),
                          ),
                        ),
                      ),
                      if (blacklisted) const BlacklistBadge(),
                    ],
                  ),
                  const SizedBox(height: Space.xxs),
                  Text.rich(
                    TextSpan(
                      text: '${d.question} · ',
                      children: [TextSpan(text: botCardSince(d.since, now), style: waitedStyle(c, late: d.late(now)))],
                    ),
                    style: context.under.copyWith(color: c.textSecondary),
                  ),
                  if (under) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Wrap(spacing: 18, runSpacing: Space.xs, children: links)),
                ],
              ),
            ),
            if (!under)
              for (final link in links) Padding(padding: const EdgeInsetsDirectional.only(start: 18), child: link),
            if (onClose != null) ...[const SizedBox(width: Space.md), AppIconButton(icon: AppIcons.close, onPressed: onClose, semanticLabel: 'סגירה')],
          ],
        );
      },
    );
  }
}

/// How long somebody has waited: louder once it is long.
TextStyle waitedStyle(AppColors c, {required bool late}) =>
    late ? TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600) : TextStyle(color: c.textSecondary, fontWeight: FontWeight.w400);

/// What there is to know before a card is answered, on a computer: the warnings, the facts, the pictures, the receipt, the
/// answers of a health form.
class CardKnowledge extends ConsumerWidget {
  const CardKnowledge({super.key, required this.decision});

  final Decision decision;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final card = decision.card!;
    final facts = factsOf(card);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        if (isBlacklisted(ref, decision))
          BlacklistLine(customerId: card.customerId, customerName: card.customerName ?? 'לקוח ללא שם', known: card.customerBlacklist),
        if (card.flagged == true) const AppBanner(message: 'בהצהרה יש תשובה שדורשת תשומת לב לפני שמקבלים את הלקוח.', tone: FeedbackTone.warning),
        if (facts.isNotEmpty) _Facts(facts),
        if (card.referenceImages.isNotEmpty)
          DecisionPart(
            title: card.referenceImages.length == 1 ? 'תמונת השראה' : '${card.referenceImages.length} תמונות השראה',
            child: ReferenceStrip(card: card),
          ),
        if (card.kind == BotCardKind.proof) CardReceipt(url: card.receiptUrl),
        if (card.kind == BotCardKind.healthForm)
          card.healthAnswers.isEmpty
              ? Text('אין תשובות להצגה בהצהרה הזו.', style: AppText.bodyMedium.copyWith(color: c.textSecondary))
              : DecisionPart(title: 'מה הלקוח ענה', child: _Answers(card.healthAnswers)),
      ],
    );
  }
}

/// A named part of an open decision.
class DecisionPart extends StatelessWidget {
  const DecisionPart({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: AppText.titleSmall.copyWith(color: context.colors.textBrand)),
      ),
      child,
    ],
  );
}

/// Label and value lines with a hairline between them. A value takes the lines it needs.
class _Facts extends StatelessWidget {
  const _Facts(this.rows);

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (label, value)) in rows.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: i == 0 ? null : Border(top: BorderSide(color: c.borderHair)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 112, child: Text(label, style: AppText.bodyMedium.copyWith(color: c.textSecondary))),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(value, textAlign: TextAlign.start, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.5)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Question over answer; what needs a look is red, with a sign.
class _Answers extends StatelessWidget {
  const _Answers(this.answers);

  final List<HealthAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, a) in answers.indexed)
          Container(
            padding: EdgeInsets.only(top: i == 0 ? 0 : Space.md, bottom: Space.md),
            decoration: BoxDecoration(
              border: i == 0 ? null : Border(top: BorderSide(color: c.borderHair)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.xxs,
              children: [
                Text(a.question, style: context.under.copyWith(color: c.textSecondary)),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    if (a.alert) AppGlyphIcon(AppIcons.alertCircle, size: 20, color: c.textDanger),
                    Expanded(
                      child: Text(a.answer, style: AppText.labelLarge.copyWith(color: a.alert ? c.textDanger : c.textPrimary)),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The receipt picture of a deposit proof; a press opens it full screen, to zoom into the amount and the reference.
class CardReceipt extends ConsumerWidget {
  const CardReceipt({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final desk = context.onDesk;
    final u = url;
    if (u == null) return Text('לא צורפה תמונה של האישור.', style: (desk ? AppText.bodyMedium : AppText.bodySmall).copyWith(color: c.textSecondary));
    final web = u.startsWith('http');
    final receipt = Pressable(
      onTap: web
          ? () => showImageViewer(
              context,
              images: [ViewerImage(url: u, label: 'אישור תשלום')],
              onDownload: (_) => ref.read(urlOpenerProvider).open(Uri.parse(u)),
            )
          : null,
      semanticLabel: 'פתיחת האישור',
      builder: (_, _) => Container(
        height: desk ? 280 : 200,
        width: desk ? 300 : null,
        padding: EdgeInsets.all(desk ? 14 : 0),
        decoration: desk
            ? BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner))
            : BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
        clipBehavior: Clip.antiAlias,
        child: web
            ? AppImage(url: u, fit: BoxFit.contain, semanticLabel: 'אישור תשלום')
            : Center(child: AppGlyphIcon(AppIcons.fileText, size: 48, color: c.iconSecondary)),
      ),
    );
    return desk ? Align(alignment: AlignmentDirectional.centerStart, child: receipt) : receipt;
  }
}

/// The answers a card offers beside each other: the one that moves it forward, the quiet ones, and what turns the customer
/// down at the far end.
class AnswerButtons extends StatelessWidget {
  const AnswerButtons({super.key, required this.lead, this.quiet = const [], this.down});

  final AppButton lead;
  final List<AppButton> quiet;
  final AppButton? down;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 10,
    runSpacing: 10,
    children: [
      Wrap(spacing: 10, runSpacing: 10, children: [lead, ...quiet]),
      ?down,
    ],
  );
}

/// The card's answers in the order and the look of a computer: the one that moves it forward, the quiet ones, and the one
/// that turns the customer down apart from them.
Widget cardButtons(BotCard card, AppButton Function(BotCardAction a) button) {
  final all = [...orderedActions(card).where((a) => !isDestructive(a)), ...card.actions.where(isDestructive)];
  final down = all.where(isDestructive).lastOrNull;
  final others = [for (final a in all) if (a != down) a];
  if (others.isEmpty) return AnswerButtons(lead: button(all.first));
  return AnswerButtons(
    lead: button(others.first),
    quiet: [for (final a in others.skip(1)) button(a)],
    down: down == null ? null : button(down),
  );
}
