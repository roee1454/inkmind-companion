import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../chats/data/chat_models.dart';
import '../../chats/data/chats_repository.dart' show chatMessageOf;
import 'parked_question_models.dart';

/// Questions the bot parked for staff (`/v1/parked-questions`, BC-087). The screens never see the wire shapes.
class ParkedQuestionsRepository {
  ParkedQuestionsRepository(this._client);

  final ApiClient _client;

  /// The questions that wait for an answer, oldest first; with [all], answered and closed ones too. [conversationId]
  /// narrows to one conversation.
  Future<List<ParkedQuestion>> list({String? conversationId, bool all = false}) => guard(() async {
    final res = await _client.api.getParkedQuestionsApi().parkedQuestionsControllerList(
      state: all ? 'all' : 'open',
      conversationId: conversationId,
    );
    return [for (final q in res.data!.questions) _question(q)];
  });

  /// Sends [text] to the customer as the answer, without taking the conversation from the bot. With [faqQuestion] the
  /// answer is also saved as a frequent question, so the bot answers it alone next time. [clientId] makes a retry safe.
  /// Fails with `parked_question_not_open` (409) when someone answered first, `whatsapp_window_closed` (409) after 24
  /// hours, `conversation_blocked` (409) and `empty_message` (400).
  Future<ChatMessage> answer(String id, String text, {required String clientId, String? faqQuestion}) => guard(() async {
    final faq = faqQuestion?.trim();
    final res = await _client.api.getParkedQuestionsApi().parkedQuestionsControllerAnswer(
      id: id,
      answerParkedQuestionDto: AnswerParkedQuestionDto(
        text: text,
        clientId: clientId,
        saveAsFaq: faq == null || faq.isEmpty ? null : AnswerParkedQuestionDtoSaveAsFaq(question: faq),
      ),
    );
    return chatMessageOf(res.data!);
  });

  /// Closes a question without sending anything from it.
  Future<void> resolve(String id, ParkedResolution how) => guard(() async {
    await _client.api.getParkedQuestionsApi().parkedQuestionsControllerResolve(
      id: id,
      resolveParkedQuestionDto: ResolveParkedQuestionDto(
        how: how == ParkedResolution.notNeeded ? ResolveParkedQuestionDtoHowEnum.notNeeded : ResolveParkedQuestionDtoHowEnum.answeredInChat,
      ),
    );
  });
}

ParkedQuestion _question(ParkedQuestionsDtoOutputQuestionsInner q) => ParkedQuestion(
  id: q.id,
  conversationId: q.conversationId,
  customerId: q.customerId,
  customerName: q.customerName,
  topic: ParkedTopic.fromWire(q.topic.value),
  question: q.question,
  customerWords: q.customerWords,
  state: ParkedState.fromWire(q.state.value),
  askCount: q.askCount,
  createdAt: q.createdAt,
  lastAskedAt: q.lastAskedAt,
  request: q.request == null
      ? null
      : ParkedRequest(id: q.request!.id, state: q.request!.state, kind: q.request!.kind?.value, artistName: q.request!.artistName),
  windowExpiresAt: q.windowExpiresAt,
  english: q.language.value == 'en',
  answer: q.answer == null ? null : ParkedAnswer(text: q.answer!.text, at: q.answer!.at, byName: q.answer!.byName),
  messageId: q.messageId,
);

/// One question from the JSON of the list route (as the tests write it).
ParkedQuestion parkedQuestionFromJson(Map<String, dynamic> j) => _question(ParkedQuestionsDtoOutputQuestionsInner.fromJson(j));

final parkedQuestionsRepositoryProvider = Provider<ParkedQuestionsRepository>(
  (ref) => ParkedQuestionsRepository(ref.watch(apiClientProvider)),
);
