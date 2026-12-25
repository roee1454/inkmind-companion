// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output_cards_inner_estimate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutputCardsInnerEstimate
_$BotCardsDtoOutputCardsInnerEstimateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BotCardsDtoOutputCardsInnerEstimate', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'durationMinutes',
          'priceMin',
          'priceMax',
          'deposit',
        ],
      );
      final val = BotCardsDtoOutputCardsInnerEstimate(
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
        priceMin: $checkedConvert('priceMin', (v) => (v as num?)?.toInt()),
        priceMax: $checkedConvert('priceMax', (v) => (v as num?)?.toInt()),
        deposit: $checkedConvert('deposit', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerEstimateToJson(
  BotCardsDtoOutputCardsInnerEstimate instance,
) => <String, dynamic>{
  'durationMinutes': instance.durationMinutes,
  'priceMin': instance.priceMin,
  'priceMax': instance.priceMax,
  'deposit': instance.deposit,
};
