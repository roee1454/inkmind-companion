import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../chats/state/chats_state.dart';
import '../../parked_questions/state/parked_questions_state.dart';
import '../logic/decisions.dart';
import 'bot_cards_state.dart';

/// Everything that waits for a person, from the decision cards, the conversations and the parked questions. All three
/// lists are live (their providers reload on the server's events), so this one is too.
final decisionsProvider = Provider<List<Decision>>((ref) {
  final cards = ref.watch(botCardsProvider).value ?? const [];
  final chats = ref.watch(chatListProvider).value?.chats ?? const [];
  final questions = ref.watch(parkedQuestionsProvider).value ?? const [];
  return decisionsOf(cards: cards, chats: chats, questions: questions, now: DateTime.now());
});

/// Whether the decisions can be shown yet: the cards loaded (the conversations load with the inbox itself).
final decisionsLoadedProvider = Provider<bool>((ref) => ref.watch(botCardsProvider).hasValue);

/// The type chip picked on the "החלטות" tab; null shows every type.
class DecisionTypeFilter extends Notifier<DecisionType?> {
  @override
  DecisionType? build() => null;

  void set(DecisionType? t) => state = t;
}

final decisionTypeFilterProvider = NotifierProvider<DecisionTypeFilter, DecisionType?>(DecisionTypeFilter.new);

/// The decisions after the type chip and the inbox search.
final visibleDecisionsProvider = Provider<List<Decision>>((ref) {
  final type = ref.watch(decisionTypeFilterProvider);
  final q = ref.watch(chatQueryProvider);
  return [
    for (final d in ref.watch(decisionsProvider))
      if ((type == null || d.type == type) && decisionMatches(d, q)) d,
  ];
});
