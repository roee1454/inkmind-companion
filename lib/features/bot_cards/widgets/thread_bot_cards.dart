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
    void go(int to) => setState(() => _index = (to + cards.length) % cards.length);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(top: BorderSide(color: c.borderDefault)),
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
                  for (var k = 0; k < cards.length; k++)
                    Pressable(
                      onTap: () => go(k),
                      borderRadius: Radii.full,
                      semanticLabel: 'החלטה ${k + 1} מתוך ${cards.length}',
                      builder: (_, _) => Padding(
                        padding: const EdgeInsets.all(Space.xs),
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(color: k == i ? c.textBrand : c.borderStrong, shape: BoxShape.circle),
                        ),
                      ),
                    ),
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
                child: _Strip(
                  key: ValueKey(card.id),
                  decision: d,
                  onOpen: () => openDecision(context, ref, d, notify: notify, inConversation: true),
                  onPrimary: () => actOnCard(context, ref, card, primaryActionOf(card.kind), notify),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({super.key, required this.decision, required this.onOpen, required this.onPrimary});

  final Decision decision;
  final VoidCallback onOpen;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = decision.card!;
    final (bg, fg) = decisionColors(c, decision.type);
    final primary = primaryActionOf(card.kind);
    final facts = decision.facts;
    return Pressable(
      onTap: onOpen,
      borderRadius: Radii.md,
      semanticLabel: '${decision.question}. פתיחת הפרטים',
      builder: (_, pressed) => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(Space.sm, Space.sm, Space.xs, Space.sm),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(color: c.borderDefault),
        ),
        child: Row(
          spacing: Space.sm,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: bg, borderRadius: Radii.circular(Radii.sm)),
              child: Icon(decisionIcon(decision.type), size: 20, color: fg),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(decision.question, style: AppText.labelMedium.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (facts.isNotEmpty)
                    Text(facts, style: AppText.caption.copyWith(color: c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (card.actions.contains(primary))
              AppButton(label: botCardActionLabel(primary, card.kind), size: AppButtonSize.small, onPressed: onPrimary),
            AppIconButton(icon: AppIcons.chevronUp, onPressed: onOpen, semanticLabel: 'כל הפרטים והאפשרויות'),
          ],
        ),
      ),
    );
  }
}
