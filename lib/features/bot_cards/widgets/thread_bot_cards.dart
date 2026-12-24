import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/bot_card_models.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../modals/card_actions.dart';
import '../modals/decision_sheet.dart';
import '../state/bot_cards_state.dart';
import 'decision_mark.dart';

/// The action a card offers beside a conversation, and what it does; null when the card allows none. A health form is read
/// before it is approved, so its button opens the answers instead of approving.
(String, VoidCallback)? threadCardAction(BuildContext context, WidgetRef ref, BotCard card, {required void Function(String, FeedbackTone) notify}) {
  if (card.kind == BotCardKind.healthForm) {
    return ('לקרוא את ההצהרה', () => openDecision(context, ref, Decision.card(card), notify: notify, inConversation: true));
  }
  final action = primaryActionOf(card.kind);
  if (!card.actions.contains(action)) return null;
  return (botCardActionLabel(action, card.kind), () => actOnCard(context, ref, card, action, notify));
}

/// The decision cards of one conversation, as one strip above the composer: what is asked, the fact that matters and
/// the primary action. The arrow (or a tap on the strip) opens the whole card. With more than one, a swipe or the dots
/// move between them. They are the same cards as on the decisions page, so deciding here takes them off there too.
class ThreadBotCards extends ConsumerStatefulWidget {
  const ThreadBotCards({super.key, required this.conversationId, required this.customerId});

  final String conversationId;
  final String customerId;

  /// The cards of this conversation; a card of a customer without a conversation id matches by customer.
  static List<BotCard> of(List<BotCard> cards, {required String conversationId, required String customerId}) => [
    for (final c in cards)
      if (c.conversationId == conversationId || (c.conversationId == null && c.customerId == customerId)) c,
  ];

  @override
  ConsumerState<ThreadBotCards> createState() => _ThreadBotCardsState();
}

class _ThreadBotCardsState extends ConsumerState<ThreadBotCards> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(botCardsProvider).value ?? const <BotCard>[];
    final cards = ThreadBotCards.of(all, conversationId: widget.conversationId, customerId: widget.customerId);
    if (cards.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    final i = _index.clamp(0, cards.length - 1);
    final card = cards[i];
    final d = Decision.card(card);
    void notify(String m, FeedbackTone tone) => AppToast.show(context, m, tone: tone);
    final action = threadCardAction(context, ref, card, notify: notify);
    void go(int to) => setState(() => _index = (to + cards.length) % cards.length);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: context.onPhone ? null : Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.sm,
          children: [
            if (cards.length > 1)
              Row(
                children: [
                  Expanded(
                    child: Text('${cards.length} החלטות מחכות', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
                  ),
                  PagerDots(count: cards.length, index: i, onSelect: go),
                ],
              ),
            GestureDetector(
              onHorizontalDragEnd: cards.length < 2
                  ? null
                  : (e) {
                      final v = e.primaryVelocity ?? 0;
                      if (v.abs() < 200) return;
                      // Right to left: a swipe towards the start (to the right) shows the next one.
                      final rtl = Directionality.of(context) == TextDirection.rtl;
                      go(i + ((v > 0) == rtl ? 1 : -1));
                    },
              child: AnimatedSwitcher(
                duration: AppMotion.tab,
                child: PendingActionBar(
                  key: ValueKey(card.id),
                  icon: decisionIcon(d.type),
                  tone: decisionTone(d.type),
                  title: d.question,
                  subtitle: d.facts,
                  actionLabel: action?.$1,
                  onAction: action?.$2,
                  onOpen: () => openDecision(context, ref, d, notify: notify, inConversation: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
