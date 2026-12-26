import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';
import '../data/bot_card_models.dart';
import '../logic/decisions.dart' show isDestructive;
import 'bot_card_modals.dart';

/// The action that moves a card forward; it gets the filled button.
BotCardAction primaryActionOf(BotCardKind k) => switch (k) {
  BotCardKind.estimate => BotCardAction.estimate,
  BotCardKind.approval => BotCardAction.approve,
  BotCardKind.proof => BotCardAction.verify,
  BotCardKind.healthForm => BotCardAction.approve,
  BotCardKind.settlement => BotCardAction.credit,
  BotCardKind.arrival => BotCardAction.arrived,
};

/// The card's actions with the primary one first, in the server's order otherwise.
List<BotCardAction> orderedActions(BotCard card) {
  final primary = primaryActionOf(card.kind);
  return [
    if (card.actions.contains(primary)) primary,
    for (final a in card.actions)
      if (a != primary) a,
  ];
}

/// What a list row offers without opening the card: the primary action and the first quiet one. Turning something
/// down is never one tap away from the list; it lives in the card.
List<BotCardAction> rowActions(BotCard card) {
  final all = orderedActions(card);
  final primary = primaryActionOf(card.kind);
  return [
    if (all.contains(primary)) primary,
    ...all.where((a) => a != primary && !isDestructive(a)).take(1),
  ];
}

AppButtonStyle actionStyle(BotCard card, BotCardAction a) => a == primaryActionOf(card.kind)
    ? AppButtonStyle.primary
    : isDestructive(a)
    ? AppButtonStyle.danger
    : AppButtonStyle.inverse;

/// On a computer the answer that turns the customer down is quiet too, and red only by its words: it opens a question.
AppButtonStyle deskActionStyle(BotCard card, BotCardAction a) => a == primaryActionOf(card.kind)
    ? AppButtonStyle.primary
    : isDestructive(a)
    ? AppButtonStyle.dangerSubtle
    : AppButtonStyle.secondary;

/// Runs one action: the ones that need a form open its sheet, the rest ask first and send.
Future<void> actOnCard(BuildContext context, WidgetRef ref, BotCard card, BotCardAction a, BotCardNotify notify) async {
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
