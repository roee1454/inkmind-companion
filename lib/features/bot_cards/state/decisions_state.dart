import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../chats/data/chats_repository.dart';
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

/// Whether all three lists answered, with rows or with a failure: before that the order is not final.
final decisionsSettledProvider = Provider<bool>(
  (ref) => [ref.watch(botCardsProvider), ref.watch(chatListProvider), ref.watch(parkedQuestionsProvider)].every((v) => v.hasValue || v.hasError),
);

/// The conversations or the questions failed to load, so some of what waits is not in the list.
final decisionsPartialProvider = Provider<bool>(
  (ref) => [ref.watch(chatListProvider), ref.watch(parkedQuestionsProvider)].any((v) => v.hasError && !v.hasValue),
);

/// The type chip picked on the "החלטות" tab; null shows every type.
class DecisionTypeFilter extends Notifier<DecisionType?> {
  @override
  DecisionType? build() => null;

  void set(DecisionType? t) => state = t;
}

final decisionTypeFilterProvider = NotifierProvider<DecisionTypeFilter, DecisionType?>(DecisionTypeFilter.new);

/// The decisions of the picked type.
final visibleDecisionsProvider = Provider<List<Decision>>((ref) {
  final type = ref.watch(decisionTypeFilterProvider);
  return [
    for (final d in ref.watch(decisionsProvider))
      if (type == null || d.type == type) d,
  ];
});

/// What the bot wrote and keeps for staff in a conversation, to read beside the list; null when it is gone. The
/// conversation itself is not loaded for it.
final draftTextProvider = FutureProvider.autoDispose.family<String?, String>(
  (ref, conversationId) async => (await ref.read(chatsRepositoryProvider).botDraft(conversationId))?.text,
  retry: (_, _) => null,
);

/// Which decision is open beside the list on a computer, by id and by place: when it leaves the list, the one that took its
/// place opens. Kept while the person is in a conversation or a customer's card, so coming back finds it.
class OpenDecision {
  String? _id;
  int _index = 0;
  DecisionType? _type;

  void open(Decision d) => _id = d.id;

  /// The open one among [visible], which is not empty and shows [type].
  Decision among(List<Decision> visible, DecisionType? type) {
    final at = visible.indexWhere((d) => d.id == _id);
    _index = at >= 0 ? at : (type == _type ? _index.clamp(0, visible.length - 1) : 0);
    _type = type;
    _id = visible[_index].id;
    return visible[_index];
  }
}

final openDecisionProvider = Provider<OpenDecision>((ref) => OpenDecision());
