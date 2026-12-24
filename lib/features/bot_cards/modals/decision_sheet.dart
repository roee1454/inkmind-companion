import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../../customers/widgets/health_answers.dart';
import '../../parked_questions/modals/answer_sheet.dart' show showParkedQuestionActions;
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../widgets/card_references.dart';
import '../widgets/decision_details.dart';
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
    if (context.onDesk) {
      return AppSheetFrame(
        header: DecisionHead(
          decision: decision,
          onChat: inConversation || decision.conversationId == null ? null : () => pick(const OpenConversation()),
          onCustomer: () => pick(const OpenCustomer()),
          onClose: () => Navigator.of(context).pop(),
        ),
        body: CardKnowledge(decision: decision),
        footer: actions.isEmpty
            ? null
            : cardButtons(card, (a) => AppButton(label: botCardActionLabel(a, card.kind), style: deskActionStyle(card, a), onPressed: () => pick(ChooseAction(a)))),
      );
    }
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
                              style: context.under.copyWith(color: c.textSecondary),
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
                if (card.kind == BotCardKind.proof) CardReceipt(url: card.receiptUrl),
                CardReferences(card: card),
                _Facts(card: card),
                if (card.kind == BotCardKind.healthForm) HealthAnswersList(answers: card.healthAnswers),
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
    final rows = factsOf(card);
    if (rows.isEmpty) return const SizedBox.shrink();
    // On a phone the facts stand on the sheet itself, a hairline between them.
    if (context.onPhone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in rows.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: i == 0 ? null : BoxDecoration(border: Border(top: BorderSide(color: c.borderDefault))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 112, child: Text(r.$1, style: context.under.copyWith(color: c.textSecondary))),
                  Expanded(child: Text(r.$2, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
                ],
              ),
            ),
        ],
      );
    }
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
                  SizedBox(width: 104, child: Text(r.$1, style: context.under.copyWith(color: c.textSecondary))),
                  Expanded(child: Text(r.$2, style: AppText.labelMedium.copyWith(color: c.textPrimary))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
