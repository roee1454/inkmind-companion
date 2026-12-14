import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bot_card_models.dart';
import '../data/bot_cards_repository.dart';

/// The open decision cards, oldest first. The server's `data.changed` events reload it (see `live_sync.dart`); a failed
/// first load shows its own retry, so Riverpod does not retry behind it.
final botCardsProvider = AsyncNotifierProvider<BotCardsController, List<BotCard>>(BotCardsController.new, retry: (_, _) => null);

class BotCardsController extends AsyncNotifier<List<BotCard>> {
  @override
  Future<List<BotCard>> build() => ref.read(botCardsRepositoryProvider).list();

  /// Reloads without blanking the page; a failure keeps the cards on screen.
  Future<void> refresh() async {
    try {
      state = AsyncData(await ref.read(botCardsRepositoryProvider).list());
    } catch (_) {
      if (state.value == null) rethrow;
    }
  }

  /// Takes a card off the list at once (it was just decided), before the reload confirms it.
  void drop(BotCard card) {
    final cur = state.value;
    if (cur != null) state = AsyncData([for (final c in cur) if (c.id != card.id) c]);
  }
}
