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
    style: $checkedConvert(
      'style',
      (v) => $enumDecodeNullable(
        _$BotCardsDtoOutputCardsInnerDetailsStyleEnumEnumMap,
        v,
        unknownValue:
            BotCardsDtoOutputCardsInnerDetailsStyleEnum.unknownDefaultOpenApi,
      ),
    ),
    references: $checkedConvert(
      'references',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
    bigPiece: $checkedConvert('bigPiece', (v) => v as bool?),
    followUpAsked: $checkedConvert('followUpAsked', (v) => v as bool),
    slotText: $checkedConvert('slotText', (v) => v as String?),
    insistEstimate: $checkedConvert('insistEstimate', (v) => v as bool?),
    declinedArtists: $checkedConvert(
      'declinedArtists',
      (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerDetailsToJson(
  BotCardsDtoOutputCardsInnerDetails instance,
) => <String, dynamic>{
  'description': ?instance.description,
  'placement': ?instance.placement,
  'size': ?instance.size,
  'style':
      ?_$BotCardsDtoOutputCardsInnerDetailsStyleEnumEnumMap[instance.style],
  'references': instance.references,
  'bigPiece': ?instance.bigPiece,
  'followUpAsked': instance.followUpAsked,
  'slotText': ?instance.slotText,
  'insistEstimate': ?instance.insistEstimate,
  'declinedArtists': ?instance.declinedArtists,
};

const _$BotCardsDtoOutputCardsInnerDetailsStyleEnumEnumMap = {
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.fineLine: 'fine_line',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.lettering: 'lettering',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.realism: 'realism',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.traditional: 'traditional',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.blackwork: 'blackwork',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.geometric: 'geometric',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.watercolor: 'watercolor',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.anime: 'anime',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.japanese: 'japanese',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.other: 'other',
  BotCardsDtoOutputCardsInnerDetailsStyleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
