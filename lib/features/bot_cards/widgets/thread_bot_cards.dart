import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/bot_card_models.dart';
import '../state/bot_cards_state.dart';
import 'bot_card_tile.dart';

/// The decision cards of one conversation, above the composer. They are the same cards as on "כרטיסי החלטה" (one
/// request, deposit or health form each), so deciding here takes the card off the list too.
class ThreadBotCards extends ConsumerWidget {
  const ThreadBotCards({super.key, required this.conversationId, required this.customerId});

  final String conversationId;
  final String customerId;

  /// The cards of this conversation; a card of a customer without a conversation id matches by customer.
  static List<BotCard> of(List<BotCard> cards, {required String conversationId, required String customerId}) => [
    for (final c in cards)
      if (c.conversationId == conversationId || (c.conversationId == null && c.customerId == customerId)) c,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(botCardsProvider).value ?? const <BotCard>[];
    final cards = of(all, conversationId: conversationId, customerId: customerId);
    if (cards.isEmpty) return const SizedBox.shrink();
    final c = context.colors;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bgCanvas,
          border: Border(top: BorderSide(color: c.borderDefault)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.sm,
            children: [
              Text(
                cards.length == 1 ? 'מחכה להחלטה שלכם' : '${cards.length} החלטות מחכות לכם',
                style: AppText.labelMedium.copyWith(color: c.textSecondary),
              ),
              for (final card in cards)
                BotCardTile(
                  key: ValueKey(card.id),
                  card: card,
                  now: DateTime.now(),
                  notify: (message, tone) => AppToast.show(context, message, tone: tone),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
