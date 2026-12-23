import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../../parked_questions/modals/answer_sheet.dart' show showParkedQuestionActions;
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../widgets/card_references.dart';
import '../widgets/decision_mark.dart';
import 'bot_card_modals.dart' show BotCardNotify;
import 'card_actions.dart';

/// What the person picked in the card's sheet. The sheet closes first and the caller runs it, so the form or the
/// confirmation that follows opens from the page, which stays when the card leaves the list.
sealed class DecisionChoice {
  const DecisionChoice();
}

class ChooseAction extends DecisionChoice {
  const ChooseAction(this.action);
  final BotCardAction action;
}

class OpenConversation extends DecisionChoice {
  const OpenConversation();
}

class OpenCustomer extends DecisionChoice {
  const OpenCustomer();
}

/// Everything needed to decide one card: who, the facts, the picture, every action the server offers.
Future<DecisionChoice?> showDecisionSheet(BuildContext context, Decision d, {bool inConversation = false}) =>
    showAdaptiveSheet<DecisionChoice>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: sheetConstraints(context),
      builder: (_) => _DecisionSheet(decision: d, now: DateTime.now(), inConversation: inConversation),
    );

/// Opens a decision: a handover or a draft is decided in its conversation; a parked question offers its answer and the
/// ways to close it; a card opens its sheet and runs the choice.
Future<void> openDecision(BuildContext context, WidgetRef ref, Decision d, {required BotCardNotify notify, bool inConversation = false}) async {
  final parked = d.parked;
  if (parked != null) {
    await showParkedQuestionActions(context, ref, parked, inThread: inConversation);
    return;
  }
  final card = d.card;
  if (card == null) {
    await context.push('${Paths.chats}/${d.conversationId}');
    return;
  }
  final choice = await showDecisionSheet(context, d, inConversation: inConversation);
  if (!context.mounted) return;
  switch (choice) {
    case ChooseAction(:final action):
      await actOnCard(context, ref, card, action, notify);
    case OpenConversation():
      await context.push('${Paths.chats}/${d.conversationId}');
    case OpenCustomer():
      await context.push('${Paths.customers}/${card.customerId}');
    case null:
  }
}

class _DecisionSheet extends ConsumerWidget {
  const _DecisionSheet({required this.decision, required this.now, required this.inConversation});

  final Decision decision;
  final DateTime now;
  final bool inConversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final card = decision.card!;
    final blacklisted = card.customerBlacklist != null || ref.watch(blacklistOfProvider(card.customerId)) != null;
    final actions = orderedActions(card);
    final primary = actions.where((a) => a == primaryActionOf(card.kind));
    final rest = actions.where((a) => a != primaryActionOf(card.kind)).toList();
    void pick(DecisionChoice choice) => Navigator.of(context).pop(choice);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xs, Space.lg, Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                Pressable(
                  onTap: () => pick(const OpenCustomer()),
                  semanticLabel: 'פתיחת הלקוח',
                  builder: (_, _) => Row(
                    spacing: Space.md,
                    children: [
                      decisionAvatar(initialsOf(card.customerName ?? '?'), decision.type, colorKey: card.customerId, blackened: blacklisted),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(decision.customerName, style: AppText.titleSmall.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(
                              '${decision.question} · ${botCardSince(card.since, now)}',
                              style: AppText.bodySmall.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Before the facts: the decision is about this customer.
                if (blacklisted) BlacklistNotice(customerId: card.customerId, customerName: card.customerName ?? 'לקוח ללא שם', known: card.customerBlacklist),
                if (card.flagged == true) const AppBanner(message: 'בהצהרה יש תשובה שדורשת תשומת לב לפני שמקבלים את הלקוח.', tone: FeedbackTone.warning),
                if (card.kind == BotCardKind.proof) _Receipt(url: card.receiptUrl),
                CardReferences(card: card),
                _Facts(card: card),
                if (card.kind == BotCardKind.healthForm) _HealthAnswers(answers: card.healthAnswers),
              ],
            ),
          ),
        ),
        Container(height: 1, color: c.borderDefault),
        Padding(
          padding: EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, Space.md + MediaQuery.viewPaddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.sm,
            children: [
              for (final a in primary)
                AppButton(label: botCardActionLabel(a, card.kind), expand: true, onPressed: () => pick(ChooseAction(a))),
              if (rest.isNotEmpty)
                Row(
                  spacing: Space.sm,
                  children: [
                    for (final a in rest)
                      Expanded(
                        child: AppButton(
                          label: botCardActionLabel(a, card.kind),
                          size: AppButtonSize.small,
                          expand: true,
                          style: actionStyle(card, a),
                          onPressed: () => pick(ChooseAction(a)),
                        ),
                      ),
                  ],
                ),
              if (!inConversation && decision.conversationId != null)
                AppButton(
                  label: 'לשיחה עם ${card.customerName ?? 'הלקוח'}',
                  icon: AppIcons.chat,
                  style: AppButtonStyle.tertiary,
                  expand: true,
                  onPressed: () => pick(const OpenConversation()),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The facts of the card as label and value rows on a quiet panel.
class _Facts extends StatelessWidget {
  const _Facts({required this.card});

  final BotCard card;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = card.details;
    final rows = <(String, String)>[
      if (card.kind == BotCardKind.estimate) ...[
        if ((d?.description ?? '').isNotEmpty) ('הרעיון', d!.description!),
        if ((d?.placement ?? '').isNotEmpty) ('מיקום', d!.placement!),
        if (botSizeLabel(d?.size).isNotEmpty) ('גודל', botSizeLabel(d?.size)),
        // The pictures themselves show above; a count only when they cannot be shown (sent before files were kept).
        if (card.referenceImages.isEmpty && (d?.references.length ?? 0) > 0) ('תמונות השראה', '${d!.references.length}'),
      ],
      if (card.amount != null) (card.kind == BotCardKind.proof ? 'סכום ששולם' : 'מקדמה', '₪${formatAmount(card.amount!)}'),
      if (card.kind != BotCardKind.estimate && card.kind != BotCardKind.healthForm && card.kind != BotCardKind.proof)
        ('סוג', botAppointmentKindLabel(card.appointmentKind)),
      if (card.artistName != null) ('מקעקע/ת', card.artistName!),
      if (card.start != null) (card.kind == BotCardKind.approval ? 'המועד שנבחר' : 'התור', botSlotLabel(card.start!)),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.xs,
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 104, child: Text(r.$1, style: AppText.bodySmall.copyWith(color: c.textSecondary))),
                  Expanded(child: Text(r.$2, style: AppText.labelMedium.copyWith(color: c.textPrimary))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// What the customer answered in the health form, question over answer, so staff read it before approving. An
/// answer that needs a look is marked with a warning tint.
class _HealthAnswers extends StatelessWidget {
  const _HealthAnswers({required this.answers});

  final List<HealthAnswer> answers;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (answers.isEmpty) {
      return Text('אין תשובות להצגה בהצהרה הזו.', style: AppText.bodySmall.copyWith(color: c.textSecondary));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text('מה הלקוח ענה', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
        for (final a in answers)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
            decoration: BoxDecoration(color: a.alert ? c.bgWarningSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.xxs,
              children: [
                Text(a.question, style: AppText.caption.copyWith(color: c.textSecondary)),
                Text(a.answer, style: AppText.labelMedium.copyWith(color: a.alert ? c.textWarning : c.textPrimary)),
              ],
            ),
          ),
      ],
    );
  }
}

/// The receipt picture of a deposit proof; tapping opens it full screen, to zoom into the amount and the reference.
class _Receipt extends ConsumerWidget {
  const _Receipt({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final u = url;
    if (u == null) return Text('לא צורפה תמונה של האישור.', style: AppText.bodySmall.copyWith(color: c.textSecondary));
    final web = u.startsWith('http');
    return Pressable(
      onTap: web
          ? () => showImageViewer(
              context,
              images: [ViewerImage(url: u, label: 'אישור תשלום')],
              onDownload: (_) => ref.read(urlOpenerProvider).open(Uri.parse(u)),
            )
          : null,
      semanticLabel: 'פתיחת האישור',
      builder: (_, _) => Container(
        height: 200,
        decoration: BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
        clipBehavior: Clip.antiAlias,
        child: web
            ? AppImage(url: u, fit: BoxFit.contain, semanticLabel: 'אישור תשלום')
            : Center(child: AppGlyphIcon(AppIcons.fileText, size: 48, color: c.iconSecondary)),
      ),
    );
  }
}
