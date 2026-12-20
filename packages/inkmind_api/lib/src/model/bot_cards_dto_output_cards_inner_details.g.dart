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
    bigPiece: $checkedConvert('bigPiece', (v) => v as bool?),
    followUpAsked: $checkedConvert('followUpAsked', (v) => v as bool),
    slotText: $checkedConvert('slotText', (v) => v as String?),
    slotSaidAt: $checkedConvert(
      'slotSaidAt',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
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
  'references': instance.references,
  'bigPiece': ?instance.bigPiece,
  'followUpAsked': instance.followUpAsked,
  'slotText': ?instance.slotText,
  'slotSaidAt': ?instance.slotSaidAt?.toIso8601String(),
  'insistEstimate': ?instance.insistEstimate,
  'declinedArtists': ?instance.declinedArtists,
};
