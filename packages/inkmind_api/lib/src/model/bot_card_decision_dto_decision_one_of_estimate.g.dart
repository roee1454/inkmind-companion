// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_card_decision_dto_decision_one_of_estimate.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardDecisionDtoDecisionOneOfEstimate
_$BotCardDecisionDtoDecisionOneOfEstimateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BotCardDecisionDtoDecisionOneOfEstimate', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'priceMin',
          'priceMax',
          'durationMinutes',
          'deposit',
        ],
      );
      final val = BotCardDecisionDtoDecisionOneOfEstimate(
        priceMin: $checkedConvert('priceMin', (v) => (v as num).toInt()),
        priceMax: $checkedConvert('priceMax', (v) => (v as num).toInt()),
        durationMinutes: $checkedConvert(
          'durationMinutes',
          (v) => (v as num).toInt(),
        ),
        sessions: $checkedConvert('sessions', (v) => (v as num?)?.toInt()),
        deposit: $checkedConvert('deposit', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$BotCardDecisionDtoDecisionOneOfEstimateToJson(
  BotCardDecisionDtoDecisionOneOfEstimate instance,
) => <String, dynamic>{
  'priceMin': instance.priceMin,
  'priceMax': instance.priceMax,
  'durationMinutes': instance.durationMinutes,
  'sessions': ?instance.sessions,
  'deposit': instance.deposit,
};
