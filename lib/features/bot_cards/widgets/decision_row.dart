import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/logic/chat_format.dart';
import '../logic/bot_card_format.dart';
import '../logic/decisions.dart';
import '../modals/bot_card_modals.dart' show BotCardNotify;
import '../modals/card_actions.dart';
import '../modals/decision_sheet.dart';
import 'decision_mark.dart';

/// One decision in the list: who, what they wait for, the fact that matters, and the action that moves it forward.
/// Tapping the row opens the whole card; a handover or a draft opens its conversation.
class DecisionRow extends ConsumerWidget {
  const DecisionRow({super.key, required this.decision, required this.now, required this.notify});

  final Decision decision;
  final DateTime now;
  final BotCardNotify notify;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final d = decision;
    final (_, tint) = decisionColors(c, d.type);
    final facts = d.facts;
    final card = d.card;
    return Pressable(
      onTap: () => openDecision(context, ref, d, notify: notify),
      borderRadius: Radii.none,
      semanticLabel: '${d.customerName}, ${d.question}',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : null, border: Border(bottom: BorderSide(color: c.borderDefault))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.md,
          children: [
            DecisionAvatar(initials: initialsOf(d.card?.customerName ?? d.customerName), type: d.type),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: Space.sm,
                    children: [
                      Expanded(
                        child: Text(d.customerName, style: AppText.labelLarge.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Text(
                        botCardSince(d.since, now),
                        style: AppText.caption.copyWith(color: d.late(now) ? c.textWarning : c.textTertiary),
                      ),
                    ],
                  ),
                  Text(d.question, style: AppText.labelMedium.copyWith(color: tint)),
                  if (facts.isNotEmpty)
                    Text(facts, style: AppText.bodySmall.copyWith(color: c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: Space.sm),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: card == null
                        ? [
                            AppButton(
                              label: d.type == DecisionType.call ? 'לשיחה' : 'לבדוק את הטיוטה',
                              size: AppButtonSize.small,
                              onPressed: () => context.push('${Paths.chats}/${d.conversationId}'),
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
