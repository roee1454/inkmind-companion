import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../settings/data/customer_bot_models.dart' show BotLevel;
import '../data/chat_models.dart';
import '../data/chats_repository.dart';
import 'thread_state.dart';

/// The reply the bot kept for staff in one conversation, or null. Loads when the thread opens and again when the thread
/// shows a new message or the server says a bot turn was written (see `live_sync.dart`).
final botDraftProvider = AsyncNotifierProvider.autoDispose
    .family<BotDraftController, BotDraft?, String>(BotDraftController.new);

class BotDraftController extends AsyncNotifier<BotDraft?> {
  BotDraftController(this.chatId);

  final String chatId;

  ChatsRepository get _repo => ref.read(chatsRepositoryProvider);

  @override
  Future<BotDraft?> build() async {
    // A message arriving (the customer's, or the one that was just sent) is when a draft appears or goes away.
    ref.listen(
      threadProvider(chatId).select((t) => t.value?.messages.lastOrNull?.id),
      (prev, next) {
        if (prev != next) refresh();
      },
    );
    return _repo.botDraft(chatId);
  }

  Future<void> refresh() async {
    try {
      state = AsyncData(await _repo.botDraft(chatId));
    } on AppError {
      // Keep what is shown; the next event loads it again.
    }
  }

  /// Sends the draft as written, or edited when [text] is given. Returns the error text, or null when it was sent.
  Future<String?> send(BotDraft draft, {String? text}) async {
    try {
      await _repo.sendBotDraft(chatId, draft.turnId, text: text);
      state = const AsyncData(null);
      await ref.read(threadProvider(chatId).notifier).refresh();
      return null;
    } on AppError catch (e) {
      if (e.code == 'bot_draft_not_pending') await refresh();
      return e.message;
    }
  }

  Future<String?> discard(BotDraft draft) async {
    try {
      await _repo.discardBotDraft(chatId, draft.turnId);
      state = const AsyncData(null);
      return null;
    } on AppError catch (e) {
      if (e.code == 'bot_draft_not_pending') await refresh();
      return e.message;
    }
  }
}

/// What staff set for each conversation during this session, kept until the conversation is loaded again: a null value
/// is "follow the studio".
final botLevelChoiceProvider =
    NotifierProvider<BotLevelChoices, Map<String, BotLevel?>>(
      BotLevelChoices.new,
    );

class BotLevelChoices extends Notifier<Map<String, BotLevel?>> {
  @override
  Map<String, BotLevel?> build() => const {};

  /// Sets the level on the server and remembers it. Returns the error text, or null.
  Future<String?> set(String chatId, BotLevel? level) async {
    try {
      final saved = await ref
          .read(chatsRepositoryProvider)
          .setBotLevel(chatId, level);
      state = {...state, chatId: saved};
      return null;
    } on AppError catch (e) {
      return e.message;
    }
  }
}

/// The language staff chose for a conversation in this session, newer than the loaded conversation.
final chatLanguageChoiceProvider =
    NotifierProvider<ChatLanguageChoices, Map<String, ChatLanguage>>(
      ChatLanguageChoices.new,
    );

class ChatLanguageChoices extends Notifier<Map<String, ChatLanguage>> {
  @override
  Map<String, ChatLanguage> build() => const {};

  /// Sets the language on the server and remembers it. Returns the error text, or null.
  Future<String?> set(String chatId, ChatLanguage language) async {
    try {
      final saved = await ref
          .read(chatsRepositoryProvider)
          .setLanguage(chatId, language);
      state = {...state, chatId: saved};
      return null;
    } on AppError catch (e) {
      return e.message;
    }
  }
}
