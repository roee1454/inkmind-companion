// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_language_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationLanguageDto _$ConversationLanguageDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConversationLanguageDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['language']);
  final val = ConversationLanguageDto(
    language: $checkedConvert(
      'language',
      (v) => $enumDecode(
        _$ConversationLanguageDtoLanguageEnumEnumMap,
        v,
        unknownValue: ConversationLanguageDtoLanguageEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ConversationLanguageDtoToJson(
  ConversationLanguageDto instance,
) => <String, dynamic>{
  'language': _$ConversationLanguageDtoLanguageEnumEnumMap[instance.language]!,
};

const _$ConversationLanguageDtoLanguageEnumEnumMap = {
  ConversationLanguageDtoLanguageEnum.he: 'he',
  ConversationLanguageDtoLanguageEnum.en: 'en',
  ConversationLanguageDtoLanguageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
