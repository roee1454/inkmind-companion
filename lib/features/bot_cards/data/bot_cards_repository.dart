import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import '../../customers/data/customer_models.dart' show BlacklistReason, CustomerBlacklist;
import 'bot_card_models.dart';

/// The decision cards of the new bot engine (`/v1/bot-cards`). The screens never see the generated DTOs.
class BotCardsRepository {
  BotCardsRepository(this._client);

  final ApiClient _client;

  Future<List<BotCard>> list() => guard(() async {
    final cards = (await _client.api.getBotCardsApi().botCardsControllerList()).data!.cards;
    return [
      for (final c in cards)
        BotCard(
          kind: switch (c.kind.value) {
            'estimate' => BotCardKind.estimate,
            'approval' => BotCardKind.approval,
            'proof' => BotCardKind.proof,
            'settlement' => BotCardKind.settlement,
            'arrival' => BotCardKind.arrival,
            _ => BotCardKind.healthForm,
          },
          entityId: c.entityId,
          customerId: c.customerId,
          conversationId: c.conversationId,
          customerName: c.customerName,
          customerBlacklist: c.customerBlacklist == null
              ? null
              : CustomerBlacklist(reason: BlacklistReason.fromWire(c.customerBlacklist!.reason.value), note: c.customerBlacklist!.note),
          participant: c.participant,
          since: c.since,
          actions: [for (final a in c.actions) ?BotCardAction.fromWire(a)],
          appointmentKind: c.appointmentKind?.value,
          artistName: c.artistName,
          start: c.start,
          details: c.details == null
              ? null
              : BotCardDetails(
                  description: c.details!.description,
                  placement: c.details!.placement,
                  size: c.details!.size,
                  references: c.details!.references,
                  followUpAsked: c.details!.followUpAsked,
                ),
          estimate: switch (c.estimate) {
            null => null,
            final e => CardEstimate(durationMinutes: e.durationMinutes, priceMin: e.priceMin, priceMax: e.priceMax, deposit: e.deposit),
          },
          amount: c.amount,
          receiptUrl: c.receiptUrl,
          flagged: c.flagged,
          healthAnswers: [
            for (final h in c.healthAnswers) HealthAnswer(question: h.question, answer: h.answer, alert: h.alert),
          ],
          referenceImages: [
            for (final i in c.referenceImages) CardImage(url: i.url, downloadUrl: i.downloadUrl, name: i.name),
          ],
        ),
    ];
  });

  /// Sends a decision. The body is `{decision: {action, …}}`, a plain map because the decision is one of nine shapes.
  /// Fails with `bot_card_not_open` (409) when somebody decided it first and `bot_card_action_invalid` (400) for an
  /// action the card does not take.
  Future<void> decide(BotCard card, Map<String, Object?> decision) => guard(() async {
    await _client.dio.post<Object?>('/v1/bot-cards/${card.kind.wire}/${card.entityId}', data: {'decision': decision});
  });

  Future<void> estimate(BotCard card, {required int priceMin, required int priceMax, required int durationMinutes, required int sessions, required int deposit}) => decide(card, {
    'action': 'estimate',
    'estimate': {'priceMin': priceMin, 'priceMax': priceMax, 'durationMinutes': durationMinutes, 'sessions': sessions, 'deposit': deposit},
  });

  Future<void> proposeSlot(BotCard card, DateTime start) => decide(card, {'action': 'propose_slot', 'start': start.toUtc().toIso8601String()});

  Future<void> reject(BotCard card, BotRejectReason reason, {String? text}) => decide(card, {
    'action': 'reject',
    'reason': reason.wire,
    if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
  });

  Future<void> simple(BotCard card, BotCardAction action) => decide(card, {'action': action.wire});
}

final botCardsRepositoryProvider = Provider<BotCardsRepository>((ref) => BotCardsRepository(ref.watch(apiClientProvider)));
