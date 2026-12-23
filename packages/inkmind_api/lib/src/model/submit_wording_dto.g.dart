// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_wording_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubmitWordingDto _$SubmitWordingDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SubmitWordingDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['templateKey', 'body']);
      final val = SubmitWordingDto(
        templateKey: $checkedConvert('templateKey', (v) => v as String),
        language: $checkedConvert(
          'language',
          (v) => $enumDecodeNullable(
            _$SubmitWordingDtoLanguageEnumEnumMap,
            v,
            unknownValue: SubmitWordingDtoLanguageEnum.unknownDefaultOpenApi,
          ),
        ),
        body: $checkedConvert('body', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$SubmitWordingDtoToJson(SubmitWordingDto instance) =>
    <String, dynamic>{
      'templateKey': instance.templateKey,
      'language': ?_$SubmitWordingDtoLanguageEnumEnumMap[instance.language],
      'body': instance.body,
    };

const _$SubmitWordingDtoLanguageEnumEnumMap = {
  SubmitWordingDtoLanguageEnum.he: 'he',
  SubmitWordingDtoLanguageEnum.en: 'en',
  SubmitWordingDtoLanguageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
