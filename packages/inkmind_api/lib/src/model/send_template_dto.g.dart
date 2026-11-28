// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_template_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendTemplateDto _$SendTemplateDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SendTemplateDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['templateName']);
      final val = SendTemplateDto(
        templateName: $checkedConvert('templateName', (v) => v as String),
        languageCode: $checkedConvert('languageCode', (v) => v as String?),
        parameters: $checkedConvert(
          'parameters',
          (v) => (v as List<dynamic>?)?.map((e) => e as String).toList(),
        ),
        renderedBody: $checkedConvert('renderedBody', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$SendTemplateDtoToJson(SendTemplateDto instance) =>
    <String, dynamic>{
      'templateName': instance.templateName,
      'languageCode': ?instance.languageCode,
      'parameters': ?instance.parameters,
      'renderedBody': ?instance.renderedBody,
    };
