// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_cards_dto_output_cards_inner_reference_images_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotCardsDtoOutputCardsInnerReferenceImagesInner
_$BotCardsDtoOutputCardsInnerReferenceImagesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('BotCardsDtoOutputCardsInnerReferenceImagesInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['url', 'downloadUrl', 'name']);
  final val = BotCardsDtoOutputCardsInnerReferenceImagesInner(
    url: $checkedConvert('url', (v) => v as String),
    downloadUrl: $checkedConvert('downloadUrl', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$BotCardsDtoOutputCardsInnerReferenceImagesInnerToJson(
  BotCardsDtoOutputCardsInnerReferenceImagesInner instance,
) => <String, dynamic>{
  'url': instance.url,
  'downloadUrl': instance.downloadUrl,
  'name': instance.name,
};
