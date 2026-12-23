// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_dto_output_styles_inner.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalyticsDtoOutputStylesInner _$AnalyticsDtoOutputStylesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AnalyticsDtoOutputStylesInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['style', 'inquiries']);
  final val = AnalyticsDtoOutputStylesInner(
    style: $checkedConvert(
      'style',
      (v) => $enumDecode(
        _$AnalyticsDtoOutputStylesInnerStyleEnumEnumMap,
        v,
        unknownValue:
            AnalyticsDtoOutputStylesInnerStyleEnum.unknownDefaultOpenApi,
      ),
    ),
    inquiries: $checkedConvert('inquiries', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$AnalyticsDtoOutputStylesInnerToJson(
  AnalyticsDtoOutputStylesInner instance,
) => <String, dynamic>{
  'style': _$AnalyticsDtoOutputStylesInnerStyleEnumEnumMap[instance.style]!,
  'inquiries': instance.inquiries,
};

const _$AnalyticsDtoOutputStylesInnerStyleEnumEnumMap = {
  AnalyticsDtoOutputStylesInnerStyleEnum.fineLine: 'fine_line',
  AnalyticsDtoOutputStylesInnerStyleEnum.lettering: 'lettering',
  AnalyticsDtoOutputStylesInnerStyleEnum.realism: 'realism',
  AnalyticsDtoOutputStylesInnerStyleEnum.traditional: 'traditional',
  AnalyticsDtoOutputStylesInnerStyleEnum.blackwork: 'blackwork',
  AnalyticsDtoOutputStylesInnerStyleEnum.geometric: 'geometric',
  AnalyticsDtoOutputStylesInnerStyleEnum.watercolor: 'watercolor',
  AnalyticsDtoOutputStylesInnerStyleEnum.anime: 'anime',
  AnalyticsDtoOutputStylesInnerStyleEnum.japanese: 'japanese',
  AnalyticsDtoOutputStylesInnerStyleEnum.other: 'other',
  AnalyticsDtoOutputStylesInnerStyleEnum.unspecified: 'unspecified',
  AnalyticsDtoOutputStylesInnerStyleEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
