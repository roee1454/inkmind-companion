import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../../chats/data/chat_models.dart';
import '../data/parked_question_models.dart';
import '../data/parked_questions_repository.dart';

/// The questions that wait for staff, in every conversation, oldest first. The server's `data.changed` events reload it
/// (see `live_sync.dart`); a failed first load leaves the strips and rows out instead of blocking a screen.
final parkedQuestionsProvider = AsyncNotifierProvider<ParkedQuestionsController, List<ParkedQuestion>>(
  ParkedQuestionsController.new,
  retry: (_, _) => null,
);

class ParkedQuestionsController extends AsyncNotifier<List<ParkedQuestion>> {
  ParkedQuestionsRepository get _repo => ref.read(parkedQuestionsRepositoryProvider);

  @override
  Future<List<ParkedQuestion>> build() => _repo.list();

  /// Reloads without blanking what is shown; a failure keeps it.
  Future<void> refresh() async {
    try {
      state = AsyncData(await _repo.list());
    } catch (_) {
      if (state.value == null) rethrow;
    }
  }

  /// Takes a question off at once (it was just answered or closed), before the reload confirms it.
  void drop(String id) {
    final cur = state.value;
    if (cur != null) state = AsyncData([for (final q in cur) if (q.id != id) q]);
  }

  /// Sends the answer. Returns null when it went, or the error: `parked_question_not_open` (someone answered first; the
  /// question leaves the list), `whatsapp_window_closed`, `conversation_blocked`, `network`, … [onSent] gets the sent
  /// message, for an open thread to show it before the live stream brings it.
  Future<AppError?> answer(
    ParkedQuestion q,
    String text, {
    required String clientId,
    String? faqQuestion,
    void Function(ChatMessage sent)? onSent,
  }) async {
    final ChatMessage sent;
    try {
      sent = await _repo.answer(q.id, text, clientId: clientId, faqQuestion: faqQuestion);
    } on AppError catch (e) {
      if (e.code == 'parked_question_not_open') _settled(q);
      return e;
    }
    onSent?.call(sent);
    _settled(q);
    return null;
  }

  /// Closes a question without sending. Returns the error text, or null.
  Future<String?> resolve(ParkedQuestion q, ParkedResolution how) async {
    try {
      await _repo.resolve(q.id, how);
    } on AppError catch (e) {
      if (e.code == 'parked_question_not_open') _settled(q);
      return e.code == 'parked_question_not_open' ? 'מישהו כבר טיפל בשאלה הזו' : e.message;
    }
    _settled(q);
    return null;
  }

  /// The question is no longer open: off the list now, and the conversation labels the answer (the answer itself
  /// reaches the open thread through the live stream, like any sent message).
  void _settled(ParkedQuestion q) {
    drop(q.id);
    ref.invalidate(conversationQuestionsProvider(q.conversationId));
    refresh();
  }
}

/// Every question of one conversation, answered and closed ones too: the thread labels the message that asked and the
/// staff message that answered. Live like the list.
final conversationQuestionsProvider = FutureProvider.autoDispose.family<List<ParkedQuestion>, String>(
  (ref, conversationId) => ref.read(parkedQuestionsRepositoryProvider).list(conversationId: conversationId, all: true),
  retry: (_, _) => null,
);

/// The waiting questions of one conversation, oldest first.
final openQuestionsOfProvider = Provider.autoDispose.family<List<ParkedQuestion>, String>((ref, conversationId) {
  final all = ref.watch(parkedQuestionsProvider).value ?? const [];
  return [for (final q in all) if (q.conversationId == conversationId && q.waiting) q];
});

/// The customers with a question waiting, for the project cards (the server sends no project link: a question belongs
/// to the customer's conversation).
final customersWithQuestionsProvider = Provider<Set<String>>((ref) {
  final all = ref.watch(parkedQuestionsProvider).value ?? const [];
  return {for (final q in all) if (q.waiting) q.customerId};
});
