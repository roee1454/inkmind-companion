// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation_language_dto_output.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationLanguageDtoOutput _$ConversationLanguageDtoOutputFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ConversationLanguageDtoOutput', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['language']);
  final val = ConversationLanguageDtoOutput(
    language: $checkedConvert(
      'language',
      (v) => $enumDecode(
        _$ConversationLanguageDtoOutputLanguageEnumEnumMap,
        v,
        unknownValue:
            ConversationLanguageDtoOutputLanguageEnum.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$ConversationLanguageDtoOutputToJson(
  ConversationLanguageDtoOutput instance,
) => <String, dynamic>{
  'language':
      _$ConversationLanguageDtoOutputLanguageEnumEnumMap[instance.language]!,
};

const _$ConversationLanguageDtoOutputLanguageEnumEnumMap = {
  ConversationLanguageDtoOutputLanguageEnum.he: 'he',
  ConversationLanguageDtoOutputLanguageEnum.en: 'en',
  ConversationLanguageDtoOutputLanguageEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
