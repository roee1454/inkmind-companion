// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'use_wording_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UseWordingDto _$UseWordingDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('UseWordingDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['templateKey', 'wordingId']);
      final val = UseWordingDto(
        templateKey: $checkedConvert('templateKey', (v) => v as String),
        language: $checkedConvert(
          'language',
          (v) => $enumDecodeNullable(
            _$UseWordingDtoLanguageEnumEnumMap,
            v,
            unknownValue: UseWordingDtoLanguageEnum.unknownDefaultOpenApi,
          ),
        ),
        wordingId: $checkedConvert('wordingId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$UseWordingDtoToJson(UseWordingDto instance) =>
    <String, dynamic>{
      'templateKey': instance.templateKey,
      'language': ?_$UseWordingDtoLanguageEnumEnumMap[instance.language],
      'wordingId': instance.wordingId,
    };

const _$UseWordingDtoLanguageEnumEnumMap = {
  UseWordingDtoLanguageEnum.he: 'he',
  UseWordingDtoLanguageEnum.en: 'en',
  UseWordingDtoLanguageEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
