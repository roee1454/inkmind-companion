// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output_cards_inner_details.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutputCardsInnerDetails _$BotCardsDtoOutputCardsInnerDetailsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardsDtoOutputCardsInnerDetails', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['references', 'followUpAsked']);
  final val = BotCardsDtoOutputCardsInnerDetails(
    description: $checkedConvert('description', (v) => v as String?),
    placement: $checkedConvert('placement', (v) => v as String?),
    size: $checkedConvert('size', (v) => v),
    references: $checkedConvert(
      'references',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    followUpAsked: $checkedConvert('followUpAsked', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerDetailsToJson(
  BotCardsDtoOutputCardsInnerDetails instance,
) => <String, dynamic>{
  'description': ?instance.description,
  'placement': ?instance.placement,
  'size': ?instance.size,
  'references': instance.references,
  'followUpAsked': instance.followUpAsked,
};
