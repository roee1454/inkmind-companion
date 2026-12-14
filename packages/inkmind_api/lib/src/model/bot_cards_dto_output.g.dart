// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutput _$BotCardsDtoOutputFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BotCardsDtoOutput', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['cards']);
      final val = BotCardsDtoOutput(
        cards: $checkedConvert(
          'cards',
          (v) => (v as List<dynamic>)
              .map(
                (e) => BotCardsDtoOutputCardsInner.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$BotCardsDtoOutputToJson(BotCardsDtoOutput instance) =>
    <String, dynamic>{'cards': instance.cards.map((e) => e.toJson()).toList()};
