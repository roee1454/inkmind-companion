import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge;
import '../../parked_questions/modals/answer_sheet.dart' show answerParkedQuestion;
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../modals/bot_card_modals.dart' show BotCardNotify;
import '../modals/card_actions.dart';
import '../modals/decision_sheet.dart';
import 'decision_mark.dart';

/// One decision in the list: who, what they wait for, the fact that matters, and the action that moves it forward.
/// Tapping the row opens the whole card; a handover or a draft opens its conversation; a parked question is answered
/// from the row and closed from its sheet.
class DecisionRow extends ConsumerWidget {
  const DecisionRow({super.key, required this.decision, required this.now, required this.notify});

  final Decision decision;
  final DateTime now;
  final BotCardNotify notify;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = decision;
    final card = d.card;
    final blacklisted = card?.customerBlacklist != null || (d.chat?.customerBlacklisted ?? false) || ref.watch(blacklistOfProvider(d.customerId)) != null;
    return ActionListRow(
      leading: decisionAvatar(initialsOf(card?.customerName ?? d.customerName), d.type, colorKey: card?.customerId ?? d.customerId, blackened: blacklisted),
      title: d.customerName,
      titleTrailing: blacklisted ? const BlacklistBadge() : null,
      label: d.question,
      labelTone: decisionTone(d.type),
      detail: d.facts,
      meta: botCardSince(d.since, now),
      metaWarning: d.late(now),
      onTap: () => openDecision(context, ref, d, notify: notify),
      actions: d.parked != null
          ? [
              AppButton(
                label: 'לענות',
                size: AppButtonSize.small,
                onPressed: () => answerParkedQuestion(context, ref, d.parked!),
              ),
            ]
          : card == null
          ? [
              AppButton(
                label: d.type == DecisionType.call ? 'לשיחה' : 'לבדוק את הטיוטה',
                size: AppButtonSize.small,
                onPressed: () => context.push('${Paths.chats}/${d.conversationId}'),
              ),
            ]
          : card.kind == BotCardKind.healthForm
          // The answers are in the card: reading them comes before approving, so the row only opens it.
          ? [
              AppButton(
                label: 'לקרוא את ההצהרה',
                size: AppButtonSize.small,
                onPressed: () => openDecision(context, ref, d, notify: notify),
              ),
            ]
          : [
              for (final a in rowActions(card))
                AppButton(
                  label: botCardActionLabel(a, card.kind),
                  size: AppButtonSize.small,
                  style: actionStyle(card, a),
                  onPressed: () => actOnCard(context, ref, card, a, notify),
                ),
            ],
    );
  }
}
