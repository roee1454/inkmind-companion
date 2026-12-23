// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_links_dto_output_links_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SourceLinksDtoOutputLinksInner _$SourceLinksDtoOutputLinksInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SourceLinksDtoOutputLinksInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['source', 'text', 'url']);
  final val = SourceLinksDtoOutputLinksInner(
    source_: $checkedConvert(
      'source',
      (v) => $enumDecode(
        _$SourceLinksDtoOutputLinksInnerSource_EnumEnumMap,
        v,
        unknownValue:
            SourceLinksDtoOutputLinksInnerSource_Enum.unknownDefaultOpenApi,
      ),
    ),
    text: $checkedConvert('text', (v) => v as String),
    url: $checkedConvert('url', (v) => v as String?),
  );
  return val;
}, fieldKeyMap: const {'source_': 'source'});

Map<String, dynamic> _$SourceLinksDtoOutputLinksInnerToJson(
  SourceLinksDtoOutputLinksInner instance,
) => <String, dynamic>{
  'source':
      _$SourceLinksDtoOutputLinksInnerSource_EnumEnumMap[instance.source_]!,
  'text': instance.text,
  'url': instance.url,
};

const _$SourceLinksDtoOutputLinksInnerSource_EnumEnumMap = {
  SourceLinksDtoOutputLinksInnerSource_Enum.instagram: 'instagram',
  SourceLinksDtoOutputLinksInnerSource_Enum.tiktok: 'tiktok',
  SourceLinksDtoOutputLinksInnerSource_Enum.facebook: 'facebook',
  SourceLinksDtoOutputLinksInnerSource_Enum.google: 'google',
  SourceLinksDtoOutputLinksInnerSource_Enum.website: 'website',
  SourceLinksDtoOutputLinksInnerSource_Enum.referral: 'referral',
  SourceLinksDtoOutputLinksInnerSource_Enum.walkIn: 'walk-in',
  SourceLinksDtoOutputLinksInnerSource_Enum.other: 'other',
  SourceLinksDtoOutputLinksInnerSource_Enum.unknown: 'unknown',
  SourceLinksDtoOutputLinksInnerSource_Enum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
